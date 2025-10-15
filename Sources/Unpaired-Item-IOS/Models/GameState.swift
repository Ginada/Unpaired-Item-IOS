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
    var correctAnswers: Int = 0
    
    // Round progress tracking
    var foundUnpairedItems: Set<UUID> = []
    var wrongSelections: Set<UUID> = []
    var totalSelections: Int = 0
    var maxSelections: Int = 0
    var isRoundComplete: Bool = false
    
    // Feedback state
    var selectedItemId: UUID? = nil
    var correctItemIds: [UUID] = []
    var showingFeedback: Bool = false
}