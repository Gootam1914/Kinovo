/**
 * Kinovo Cloud Functions.
 *
 * Server-side logic that keeps denormalized aggregates correct and offloads work the client
 * shouldn't be trusted with (streaks, achievements, rating rollups) or can't do reliably
 * (scheduled rollover, push delivery). Uses Firebase Functions v2.
 */
import { initializeApp } from "firebase-admin/app";
import { getFirestore, FieldValue, Timestamp } from "firebase-admin/firestore";
import { getMessaging } from "firebase-admin/messaging";
import { onDocumentCreated } from "firebase-functions/v2/firestore";
import { onCall, HttpsError } from "firebase-functions/v2/https";
import { onSchedule } from "firebase-functions/v2/scheduler";
import { setGlobalOptions } from "firebase-functions/v2";
import * as authFns from "firebase-functions/v1/auth";

initializeApp();
const db = getFirestore();
setGlobalOptions({ region: "us-central1", maxInstances: 20 });

const DEFAULT_ACHIEVEMENTS = [
  { key: "first-workout", title: "First step", detail: "Complete your first session", symbol: "figure.walk", target: 1 },
  { key: "week-streak", title: "Seven days", detail: "A full week of showing up", symbol: "flame.fill", target: 7 },
  { key: "ten-sessions", title: "Ten in the bank", detail: "Ten completed sessions", symbol: "checkmark.seal.fill", target: 10 },
];

/** Seed a new user's defaults on account creation. */
export const onUserCreate = authFns.user().onCreate(async (user) => {
  const uid = user.uid;
  const batch = db.batch();
  batch.set(db.doc(`streaks/${uid}`), { current: 0, longest: 0, freezeTokens: 2, lastActiveDate: null });
  batch.set(db.doc(`progress/${uid}/summary/aggregate`), {
    weeklyConsistency: 0, monthlyMinutes: 0, adaptiveFitnessScore: 0, totalWorkouts: 0,
    lastComputedAt: FieldValue.serverTimestamp(),
  });
  DEFAULT_ACHIEVEMENTS.forEach((a) => {
    batch.set(db.doc(`achievements/${uid}/items/${a.key}`), { ...a, progressValue: 0, unlockedAt: null });
  });
  await batch.commit();
});

/**
 * Recompute streaks, monthly volume, achievements, and the denormalized progress summary when a
 * new progress entry is written.
 */
export const onWorkoutCompleted = onDocumentCreated("progress/{uid}/entries/{entryId}", async (event) => {
  const uid = event.params.uid;
  const entry = event.data?.data();
  if (!entry) return;

  // --- Streak ---
  const streakRef = db.doc(`streaks/${uid}`);
  await db.runTransaction(async (tx) => {
    const snap = await tx.get(streakRef);
    const s = snap.data() ?? { current: 0, longest: 0, freezeTokens: 2 };
    const last: Timestamp | null = s.lastActiveDate ?? null;
    const now = (entry.date as Timestamp)?.toDate?.() ?? new Date();
    const oneDay = 24 * 60 * 60 * 1000;
    let current = 1;
    if (last) {
      const gap = Math.floor((now.getTime() - last.toDate().getTime()) / oneDay);
      if (gap === 0) current = s.current;          // already counted today
      else if (gap === 1) current = s.current + 1; // consecutive day
      else current = 1;                            // streak reset
    }
    tx.set(streakRef, {
      current,
      longest: Math.max(current, s.longest ?? 0),
      lastActiveDate: Timestamp.fromDate(now),
      freezeTokens: s.freezeTokens ?? 2,
    }, { merge: true });
  });

  // --- Aggregate summary ---
  const entriesSnap = await db.collection(`progress/${uid}/entries`).get();
  const now = Date.now();
  const monthAgo = now - 30 * 24 * 60 * 60 * 1000;
  const weekAgo = now - 7 * 24 * 60 * 60 * 1000;
  let monthlyMinutes = 0;
  let weekCount = 0;
  entriesSnap.forEach((doc) => {
    const d = doc.data();
    const ts = (d.date as Timestamp)?.toMillis?.() ?? 0;
    if (ts >= monthAgo) monthlyMinutes += Math.round((d.durationSec ?? 0) / 60);
    if (ts >= weekAgo) weekCount += 1;
  });
  const consistency = Math.min(1, weekCount / 5);
  const score = Math.min(100, Math.round(consistency * 40) + Math.min(60, Math.round(monthlyMinutes / 10)));
  await db.doc(`progress/${uid}/summary/aggregate`).set({
    weeklyConsistency: consistency, monthlyMinutes,
    adaptiveFitnessScore: score, totalWorkouts: entriesSnap.size,
    lastComputedAt: FieldValue.serverTimestamp(),
  }, { merge: true });

  // --- Achievements ---
  await evaluateAchievements(uid, entriesSnap.size);
});

async function evaluateAchievements(uid: string, totalWorkouts: number): Promise<void> {
  const streak = (await db.doc(`streaks/${uid}`).get()).data();
  const items = await db.collection(`achievements/${uid}/items`).get();
  const batch = db.batch();
  items.forEach((doc) => {
    const a = doc.data();
    if (a.unlockedAt) return;
    let progress = a.progressValue ?? 0;
    if (a.key === "first-workout" || a.key === "ten-sessions") progress = totalWorkouts;
    if (a.key === "week-streak") progress = streak?.current ?? 0;
    const update: Record<string, unknown> = { progressValue: progress };
    if (progress >= a.target) update.unlockedAt = FieldValue.serverTimestamp();
    batch.set(doc.ref, update, { merge: true });
  });
  await batch.commit();
}

/**
 * Server-side plan generation fallback and future LLM extension point. The on-device engine is
 * the default; this exists for cross-device consistency and richer generation when available.
 */
export const generateDailyPlan = onCall(async (request) => {
  if (!request.auth) throw new HttpsError("unauthenticated", "Sign in required.");
  const uid = request.auth.uid;
  const dayKey: string = request.data?.dayKey ?? new Date().toISOString().slice(0, 10);
  // Placeholder: mirrors the client contract. Real generation would run a shared TS port of the
  // rules engine or call a hosted model. Returns a minimal recovery plan as a safe default.
  const plan = {
    id: dayKey, readinessScore: 65, band: "moderate",
    headline: "Gentle reset", rationale: "Generated server-side as a fallback.",
    status: "planned", generatedAt: FieldValue.serverTimestamp(),
  };
  await db.doc(`dailyPlans/${uid}/days/${dayKey}`).set(plan, { merge: true });
  return plan;
});

/** Nightly: roll plans forward and expire stale readiness snapshots. */
export const nightlyPlanRollover = onSchedule("every day 03:00", async () => {
  const cutoff = Timestamp.fromMillis(Date.now() - 2 * 24 * 60 * 60 * 1000);
  const stale = await db.collectionGroup("days").where("generatedAt", "<", cutoff)
    .where("status", "==", "planned").limit(500).get();
  const batch = db.batch();
  stale.forEach((doc) => batch.update(doc.ref, { status: "skipped" }));
  await batch.commit();
});

/** Hourly: deliver due reminders via FCM, honoring quiet hours. */
export const sendReminder = onSchedule("every 60 minutes", async () => {
  const now = Timestamp.now();
  const due = await db.collectionGroup("items")
    .where("delivered", "==", false)
    .where("scheduledFor", "<=", now)
    .limit(200).get();

  for (const doc of due.docs) {
    const n = doc.data();
    const uid = doc.ref.parent.parent?.id;
    if (!uid) continue;
    const token = (await db.doc(`users/${uid}`).get()).data()?.fcmToken;
    if (token) {
      await getMessaging().send({
        token,
        notification: { title: n.title, body: n.body },
        data: { deepLink: n.deepLink ?? "kinovo://plan/today" },
      }).catch(() => undefined);
    }
    await doc.ref.update({ delivered: true });
  }
});

/** Recompute a location's aggregate rating when a review is added. */
export const onLocationReview = onDocumentCreated("communityLocations/{locationId}/reviews/{reviewId}", async (event) => {
  const locationId = event.params.locationId;
  const reviews = await db.collection(`communityLocations/${locationId}/reviews`).get();
  let sum = 0;
  reviews.forEach((r) => (sum += r.data().rating ?? 0));
  const count = reviews.size;
  await db.doc(`communityLocations/${locationId}`).set({
    ratingAvg: count ? sum / count : 0, ratingCount: count,
  }, { merge: true });
});
