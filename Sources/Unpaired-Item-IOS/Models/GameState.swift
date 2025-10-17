//
//  GameState.swift
//  Unpaired-Item-IOS
//
//  Created by Gina Adamova on 2025-10-14.
//


struct GameState {
    var currentLevel: GameLevel
    var currentRoundIndex: Int = 0
    var remainingTime: TimeInterval
    var score: Int = 0
    var isLevelComplete: Bool = false
    var completedChallenges: Int = 0  // Track successfully completed challenges (0-3)
    
    // Round progress tracking
    var foundUnpairedItems: Set<UUID> = []
    var wrongSelections: Set<UUID> = []
    var totalSelections: Int = 0
    var maxSelections: Int = 0
    var isRoundComplete: Bool = false
    var needsRetry: Bool = false  // Flag for when challenge failed and needs retry
    
    // Feedback state
    var selectedItemId: UUID? = nil
    var correctItemIds: [UUID] = []
    var showingFeedback: Bool = false
    
    // Animation state
    var animatedItems: Set<UUID> = []
    var isAnimatingRound: Bool = false
    
    // Selection feedback state
    var lastSelectionCorrect: Bool? = nil  // nil = no recent selection, true = correct, false = wrong
}