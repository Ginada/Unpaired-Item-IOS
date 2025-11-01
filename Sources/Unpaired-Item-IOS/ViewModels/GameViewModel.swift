//
//  UnpairedItemsCoordinator.swift
//  MakeoverGame-iOS
//
//  Created by Gina Adamova on 2025-10-23.
//

import Foundation
import Combine

@MainActor
class GameViewModel: ObservableObject {
    @Published var state: GameState
    
    private let eventManager = GameEventManager.shared
    private var timer: AnyCancellable?
    private var isLevelStarted: Bool = false
    
    init(level: GameLevel) {
        self.state = GameState(
            currentLevel: level,
            remainingTime: level.timeLimit
        )
        print("🎮 GameViewModel initialized with \(level.timeLimit) seconds")
    }
    
    func startLevel() {
        guard !isLevelStarted else { return }
        isLevelStarted = true
        
        // Reset selection tracking for the first round
        let currentRound = state.currentLevel.rounds[state.currentRoundIndex]
        state.totalSelections = 0
        state.maxSelections = currentRound.uniqueItems.count
        state.foundUnpairedItems.removeAll()
        state.wrongSelections.removeAll()
        
        print("🚀 Starting level with \(state.remainingTime) seconds, \(state.maxSelections) selections allowed")
        startTimer()
        
        // Start animation for initial round
        startRoundAnimation()
    }
    
    private func startTimer() {
        // Cancel any existing timer
        timer?.cancel()
        
        print("⏰ Starting timer with \(state.remainingTime) seconds")
        
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }
                
                if self.state.remainingTime > 0 && !self.state.isLevelComplete {
                    self.state.remainingTime -= 1
                } else if self.state.remainingTime <= 0 && !self.state.isLevelComplete {
                    self.failLevel()
                }
            }
    }
    
    func stopLevel() {
        timer?.cancel()
        timer = nil
        isLevelStarted = false
        
        // Clear state to release memory
        state.animatedItems.removeAll(keepingCapacity: false)
        state.foundUnpairedItems.removeAll(keepingCapacity: false)
        state.wrongSelections.removeAll(keepingCapacity: false)
        state.correctItemIds.removeAll(keepingCapacity: false)
    }
    
    func selectItem(_ item: GameItem) {
        // Block taps if level not started or completely finished
        guard isLevelStarted && !state.isLevelComplete else {
            print("🚫 Item tap ignored - Level started: \(isLevelStarted), Complete: \(state.isLevelComplete)")
            return
        }
        
        // Block taps if round is complete (during feedback or transition)
        guard !state.isRoundComplete else {
            print("🚫 Item tap ignored - Round complete, showing feedback")
            return
        }
        
        // Check if already selected (correct or wrong)
        if state.foundUnpairedItems.contains(item.id) || state.wrongSelections.contains(item.id) {
            print("🔄 Item already selected!")
            return
        }
        
        // Check if we've used all selections
        if state.totalSelections >= state.maxSelections {
            print("🚫 No more selections available!")
            return
        }
        
        print("👆 Item tapped: \(item.imageName)")
        
        let round = state.currentLevel.rounds[state.currentRoundIndex]
        let isCorrect = round.uniqueItems.contains(where: { $0.imageName == item.imageName && $0.isUnique })
        
        // Increment selection count
        state.totalSelections += 1
        
        let hasMultipleUnpairedItems = round.uniqueItems.count > 1
        
        if isCorrect {
            // Correct answer
            print("✅ Correct unpaired item found!")
            state.foundUnpairedItems.insert(item.id)
            
            // Log correct selection event
            eventManager.logEvent(
                .unpairedSelectCorrect,
                level: state.currentLevel.levelNumber,
                round: state.currentRoundIndex + 1,
                metadata: [
                    "item_name": item.imageName,
                    "selection_count": state.totalSelections,
                    "unpaired_items_count": round.uniqueItems.count
                ]
            )
            
            // Post notification for sound coordinator
            NotificationCenter.default.post(name: .unpairedSelectCorrect, object: nil)
            
            // Check if all items found
            let allItemsFound = state.foundUnpairedItems.count == round.uniqueItems.count
            if allItemsFound {
                // Perfect score - challenge succeeded
                print("✅ Challenge \(state.currentRoundIndex + 1) completed successfully!")
                state.isRoundComplete = true
                state.completedChallenges += 1
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    self.nextChallenge()
                }
            }
        } else {
            // Wrong answer
            print("❌ Wrong answer!")
            state.wrongSelections.insert(item.id)
            state.isRoundComplete = true
            
            // Log incorrect selection event
            eventManager.logEvent(
                .unpairedSelectWrong,
                level: state.currentLevel.levelNumber,
                round: state.currentRoundIndex + 1,
                metadata: [
                    "item_name": item.imageName,
                    "selection_count": state.totalSelections,
                    "unpaired_items_count": round.uniqueItems.count,
                    "multiple_unpaired": hasMultipleUnpairedItems
                ]
            )
            
            // Post notification for sound coordinator
            NotificationCenter.default.post(name: .unpairedSelectWrong, object: nil)
            
            if hasMultipleUnpairedItems {
                // Multiple unpaired items - any wrong answer triggers immediate retry
                print("❌ Challenge \(state.currentRoundIndex + 1) failed immediately - wrong selection in multi-item challenge")
                state.needsRetry = true
                
                // Wait 0.5 seconds before showing correct answers and retrying
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self.showCorrectAnswersAndRetry()
                }
            } else {
                // Single unpaired item - continue until all selections used or correct item found
                let allSelectionsUsed = state.totalSelections >= state.maxSelections
                if allSelectionsUsed {
                    print("❌ Challenge \(state.currentRoundIndex + 1) failed - all selections used")
                    state.needsRetry = true
                    
                    // Wait 0.5 seconds before showing correct answers
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        self.showCorrectAnswersAndRetry()
                    }
                } else {
                    // Still have selections left, continue playing
                    state.isRoundComplete = false
                }
            }
        }
    }
    
    private func showCorrectAnswersAndRetry() {
        let round = state.currentLevel.rounds[state.currentRoundIndex]
        
        // Show all correct answers for 1 second
        state.correctItemIds = round.uniqueItems.map { $0.id }
        state.showingFeedback = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.clearFeedback()
            self.retryChallenge()
        }
    }
    
    private func retryChallenge() {
        print("🔄 Retrying challenge \(state.currentRoundIndex + 1) with new randomized items")
        regenerateCurrentRound()
    }
    
    private func clearFeedback() {
        state.selectedItemId = nil
        state.correctItemIds = []
        state.showingFeedback = false
    }
    
    func nextChallenge() {
        if state.completedChallenges < 3 {
            // Move to next challenge if not all completed
            if state.currentRoundIndex + 1 < state.currentLevel.rounds.count {
                state.currentRoundIndex += 1
            }
            
            regenerateCurrentRound()
            print("🔄 Starting challenge \(state.completedChallenges + 1)/3, \(state.maxSelections) selections allowed, \(state.remainingTime)s remaining")
        } else {
            // All 3 challenges completed successfully
            completeLevel()
        }
    }
    
    private func regenerateCurrentRound() {
        // Clear animated items before regenerating to release memory
        state.animatedItems.removeAll()
        
        // Regenerate the current round with new randomized items but same grid structure
        let currentRound = state.currentLevel.rounds[state.currentRoundIndex]
        let newRound = LevelGenerator.regenerateRound(
            gridSize: currentRound.gridSize,
            level: state.currentLevel.levelNumber
        )
        
        // Update the current round in the level
        state.currentLevel.rounds[state.currentRoundIndex] = newRound
        
        // Reset round state - clear all sets to release memory
        state.foundUnpairedItems.removeAll(keepingCapacity: false)
        state.wrongSelections.removeAll(keepingCapacity: false)
        state.correctItemIds.removeAll(keepingCapacity: false)
        state.totalSelections = 0
        state.maxSelections = newRound.uniqueItems.count
        state.isRoundComplete = false
        state.needsRetry = false
        state.showingFeedback = false
        state.selectedItemId = nil
        
        // Start animation for new round
        startRoundAnimation()
    }
    
    func completeLevel() {
        print("🎉 Level completed! All 3 challenges finished with time remaining: \(state.remainingTime)s")
        state.isLevelComplete = true
        stopLevel()
        onLevelComplete?(true)  // Level success
    }
    
    var onLevelComplete: ((Bool) -> Void)?
    
    func failLevel() {
        print("❌ Level failed - time up! Completed \(state.currentRoundIndex + 1)/\(state.currentLevel.rounds.count) rounds")
        
        // Stop the timer but keep level started for feedback display
        timer?.cancel()
        timer = nil
        
        // Show correct answers for current round if not complete yet
        if !state.isRoundComplete {
            state.isRoundComplete = true
            let round = state.currentLevel.rounds[state.currentRoundIndex]
            let allItemsFound = state.foundUnpairedItems.count == round.uniqueItems.count
            
            if !allItemsFound {
                // Wait 0.5 seconds, then show correct answers for 1 second before failing
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self.state.correctItemIds = round.uniqueItems.map { $0.id }
                    self.state.showingFeedback = true
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        self.state.isLevelComplete = true
                        self.isLevelStarted = false  // Only stop level interaction at the very end
                        self.onLevelComplete?(false)  // Level failed
                    }
                }
                return
            }
        }
        
        // Time ran out but current round was already complete
        state.isLevelComplete = true
        isLevelStarted = false
        onLevelComplete?(false)  // Level failed due to time
    }
    
    // MARK: - Animation Methods
    func animateItem(_ itemId: UUID) {
        state.animatedItems.insert(itemId)
    }
    
    func startRoundAnimation() {
        state.isAnimatingRound = true
        state.animatedItems.removeAll()
        
        let currentRound = state.currentLevel.rounds[state.currentRoundIndex]
        let gridColumns = currentRound.gridSize.columns
        let totalRows = (currentRound.items.count + gridColumns - 1) / gridColumns
        
        // Calculate total animation time
        let totalAnimationTime = Double(totalRows) * 0.15 + 0.6 // 0.15s per row + 0.6s spring duration
        
        // Enable interactions after animation completes
        DispatchQueue.main.asyncAfter(deadline: .now() + totalAnimationTime) {
            self.state.isAnimatingRound = false
        }
    }
}
