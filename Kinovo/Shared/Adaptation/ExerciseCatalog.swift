import Foundation

/// A seed, in-memory exercise library. In production the canonical library lives in the
/// `exerciseLibrary` Firestore collection and is cached locally; this catalog guarantees the
/// engine can always compose a plan fully offline, and doubles as deterministic test data.
///
/// Coverage is intentionally broad: bodyweight, equipment, cardio, mobility, recovery,
/// plus seated and wheelchair-friendly variants so no one is excluded from a plan.
public enum ExerciseCatalog {
    public static let all: [Exercise] = strength + cardio + mobility + recovery

    // MARK: Strength

    static let strength: [Exercise] = [
        Exercise(id: "bw-squat", name: "Bodyweight squat", category: .strength,
                 primaryRegions: [.legs, .hips], difficulty: .easy, lowImpact: true,
                 instructions: ["Stand with feet shoulder-width apart.", "Sit back and down, chest tall.", "Drive through your heels to stand."],
                 substitutions: ["chair-squat", "wall-sit", "seated-leg-extension"]),
        Exercise(id: "chair-squat", name: "Chair squat", category: .strength,
                 primaryRegions: [.legs, .hips], difficulty: .gentle, lowImpact: true,
                 instructions: ["Sit tall at the edge of a sturdy chair.", "Stand up without using your hands.", "Lower back down with control."],
                 substitutions: ["bw-squat", "seated-leg-extension"]),
        Exercise(id: "wall-sit", name: "Wall sit", category: .strength,
                 primaryRegions: [.legs], difficulty: .moderate, lowImpact: true,
                 instructions: ["Slide down a wall until thighs are parallel.", "Hold, breathing steadily."],
                 substitutions: ["chair-squat", "bw-squat"]),
        Exercise(id: "pushup", name: "Push-up", category: .strength,
                 primaryRegions: [.chest, .arms, .core], difficulty: .moderate, lowImpact: true,
                 instructions: ["Hands under shoulders, body in a line.", "Lower with elbows tucked.", "Press back up."],
                 substitutions: ["incline-pushup", "seated-chest-press-band", "wall-pushup"]),
        Exercise(id: "incline-pushup", name: "Incline push-up", category: .strength,
                 primaryRegions: [.chest, .arms], difficulty: .easy, lowImpact: true,
                 instructions: ["Hands on a counter or bench.", "Lower your chest to the edge.", "Press away."],
                 substitutions: ["wall-pushup", "pushup"]),
        Exercise(id: "wall-pushup", name: "Wall push-up", category: .strength,
                 primaryRegions: [.chest, .arms], difficulty: .gentle, seatedFriendly: false, lowImpact: true,
                 instructions: ["Stand arm's length from a wall.", "Bend elbows to bring your chest close.", "Push back."],
                 substitutions: ["incline-pushup"]),
        Exercise(id: "seated-chest-press-band", name: "Seated band chest press", category: .strength,
                 primaryRegions: [.chest, .arms], equipment: [.resistanceBands], difficulty: .easy,
                 seatedFriendly: true, wheelchairFriendly: true, lowImpact: true,
                 instructions: ["Anchor a band behind you.", "Press both handles forward.", "Return slowly."],
                 substitutions: ["seated-shoulder-press-band"]),
        Exercise(id: "db-row", name: "Dumbbell row", category: .strength,
                 primaryRegions: [.back, .arms], equipment: [.dumbbells], difficulty: .moderate,
                 seatedFriendly: true, lowImpact: true,
                 instructions: ["Hinge at the hips, back flat.", "Pull the weight to your ribs.", "Lower with control."],
                 substitutions: ["band-row", "seated-band-row"]),
        Exercise(id: "seated-band-row", name: "Seated band row", category: .strength,
                 primaryRegions: [.back, .arms], equipment: [.resistanceBands], difficulty: .easy,
                 seatedFriendly: true, wheelchairFriendly: true, lowImpact: true,
                 instructions: ["Loop a band around your feet or an anchor.", "Pull elbows back.", "Release slowly."],
                 substitutions: ["band-row", "db-row"]),
        Exercise(id: "band-row", name: "Band row", category: .strength,
                 primaryRegions: [.back], equipment: [.resistanceBands], difficulty: .easy, lowImpact: true,
                 substitutions: ["seated-band-row", "db-row"]),
        Exercise(id: "seated-shoulder-press-band", name: "Seated band shoulder press", category: .strength,
                 primaryRegions: [.shoulders, .arms], equipment: [.resistanceBands], difficulty: .easy,
                 seatedFriendly: true, wheelchairFriendly: true, lowImpact: true,
                 substitutions: ["seated-chest-press-band"]),
        Exercise(id: "seated-leg-extension", name: "Seated leg extension", category: .strength,
                 primaryRegions: [.legs], difficulty: .gentle, seatedFriendly: true, lowImpact: true,
                 instructions: ["Sit tall in a chair.", "Straighten one knee, hold briefly.", "Lower and switch."],
                 substitutions: ["chair-squat"]),
        Exercise(id: "glute-bridge", name: "Glute bridge", category: .strength,
                 primaryRegions: [.hips, .core], difficulty: .easy, lowImpact: true,
                 instructions: ["Lie on your back, knees bent.", "Lift hips to a straight line.", "Lower slowly."],
                 substitutions: ["chair-squat"]),
        Exercise(id: "plank", name: "Forearm plank", category: .strength,
                 primaryRegions: [.core], difficulty: .moderate, lowImpact: true,
                 instructions: ["Forearms down, body in a line.", "Brace your core.", "Hold, breathing evenly."],
                 substitutions: ["seated-core-brace", "deadbug"]),
        Exercise(id: "deadbug", name: "Dead bug", category: .strength,
                 primaryRegions: [.core], difficulty: .easy, lowImpact: true,
                 substitutions: ["plank", "seated-core-brace"]),
        Exercise(id: "seated-core-brace", name: "Seated core brace", category: .strength,
                 primaryRegions: [.core], difficulty: .gentle, seatedFriendly: true, wheelchairFriendly: true,
                 lowImpact: true, substitutions: ["deadbug"]),
    ]

    // MARK: Cardio

    static let cardio: [Exercise] = [
        Exercise(id: "march-in-place", name: "March in place", category: .cardio,
                 primaryRegions: [.legs], difficulty: .gentle, lowImpact: true,
                 instructions: ["Lift knees at a comfortable pace.", "Pump your arms.", "Keep breathing easy."],
                 substitutions: ["seated-march", "brisk-walk"]),
        Exercise(id: "seated-march", name: "Seated march", category: .cardio,
                 primaryRegions: [.legs, .core], difficulty: .gentle, seatedFriendly: true,
                 wheelchairFriendly: true, lowImpact: true,
                 substitutions: ["arm-cycles", "march-in-place"]),
        Exercise(id: "arm-cycles", name: "Seated arm cycles", category: .cardio,
                 primaryRegions: [.arms, .shoulders], difficulty: .easy, seatedFriendly: true,
                 wheelchairFriendly: true, lowImpact: true,
                 substitutions: ["seated-march"]),
        Exercise(id: "brisk-walk", name: "Brisk walk", category: .cardio,
                 primaryRegions: [.legs], difficulty: .easy, lowImpact: true,
                 instructions: ["Walk at a pace where talking is possible but takes effort."],
                 substitutions: ["march-in-place"]),
        Exercise(id: "jumping-jacks", name: "Jumping jacks", category: .cardio,
                 primaryRegions: [.legs, .shoulders], difficulty: .moderate, lowImpact: false,
                 substitutions: ["step-jacks", "march-in-place"]),
        Exercise(id: "step-jacks", name: "Step jacks", category: .cardio,
                 primaryRegions: [.legs], difficulty: .easy, lowImpact: true,
                 instructions: ["Step one foot out at a time instead of jumping."],
                 substitutions: ["march-in-place"]),
        Exercise(id: "high-knees", name: "High knees", category: .cardio,
                 primaryRegions: [.legs, .core], difficulty: .challenging, lowImpact: false,
                 substitutions: ["march-in-place", "step-jacks"]),
    ]

    // MARK: Mobility & balance

    static let mobility: [Exercise] = [
        Exercise(id: "cat-cow", name: "Cat–cow", category: .mobility,
                 primaryRegions: [.back, .core], difficulty: .gentle, lowImpact: true,
                 instructions: ["On all fours, alternate arching and rounding your spine with your breath."],
                 substitutions: ["seated-spinal-rotation"]),
        Exercise(id: "seated-spinal-rotation", name: "Seated spinal rotation", category: .mobility,
                 primaryRegions: [.back], difficulty: .gentle, seatedFriendly: true, wheelchairFriendly: true,
                 lowImpact: true, substitutions: ["cat-cow"]),
        Exercise(id: "hip-flexor-stretch", name: "Hip flexor stretch", category: .mobility,
                 primaryRegions: [.hips], difficulty: .gentle, lowImpact: true,
                 substitutions: ["seated-figure-four"]),
        Exercise(id: "seated-figure-four", name: "Seated figure-four stretch", category: .mobility,
                 primaryRegions: [.hips], difficulty: .gentle, seatedFriendly: true, lowImpact: true,
                 substitutions: ["hip-flexor-stretch"]),
        Exercise(id: "shoulder-rolls", name: "Shoulder rolls", category: .mobility,
                 primaryRegions: [.shoulders, .neck], difficulty: .gentle, seatedFriendly: true,
                 wheelchairFriendly: true, lowImpact: true, substitutions: []),
        Exercise(id: "ankle-circles", name: "Ankle circles", category: .mobility,
                 primaryRegions: [.ankles], difficulty: .gentle, seatedFriendly: true, lowImpact: true,
                 substitutions: []),
        Exercise(id: "single-leg-balance", name: "Single-leg balance", category: .balance,
                 primaryRegions: [.legs, .ankles], difficulty: .easy, lowImpact: true,
                 substitutions: ["seated-marching-balance"]),
        Exercise(id: "seated-marching-balance", name: "Seated marching balance", category: .balance,
                 primaryRegions: [.core], difficulty: .gentle, seatedFriendly: true, lowImpact: true,
                 substitutions: []),
    ]

    // MARK: Recovery & breathing

    static let recovery: [Exercise] = [
        Exercise(id: "box-breathing", name: "Box breathing", category: .breathing,
                 primaryRegions: [], difficulty: .gentle, seatedFriendly: true, wheelchairFriendly: true,
                 lowImpact: true,
                 instructions: ["Inhale 4 counts.", "Hold 4.", "Exhale 4.", "Hold 4. Repeat."],
                 substitutions: ["diaphragm-breathing"]),
        Exercise(id: "diaphragm-breathing", name: "Diaphragmatic breathing", category: .breathing,
                 primaryRegions: [], difficulty: .gentle, seatedFriendly: true, wheelchairFriendly: true,
                 lowImpact: true, substitutions: ["box-breathing"]),
        Exercise(id: "gentle-neck-stretch", name: "Gentle neck stretch", category: .recovery,
                 primaryRegions: [.neck], difficulty: .gentle, seatedFriendly: true, wheelchairFriendly: true,
                 lowImpact: true, substitutions: ["shoulder-rolls"]),
        Exercise(id: "full-body-stretch", name: "Full-body stretch flow", category: .recovery,
                 primaryRegions: [.back, .hips, .shoulders], difficulty: .gentle, lowImpact: true,
                 substitutions: ["gentle-neck-stretch"]),
    ]

    public static func exercise(id: String) -> Exercise? { all.first { $0.id == id } }
}
