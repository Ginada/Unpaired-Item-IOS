//
//  GameViewModel.swift
//  Unpaired-Item-IOS
//
//  Created by Gina Adamova on 2025-10-14.
//


import SwiftUI
import Combine

@MainActor
class GameViewModel: ObservableObject {
    @Published var state: GameState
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
    }
    
    private func startTimer() {
        // Cancel any existing timer
        timer?.cancel()
        
        print("⏰ Starting timer with \(state.remainingTime) seconds")
        
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }
                print("⏱️ Timer tick: \(self.state.remainingTime)")
                
                if self.state.remainingTime > 0 && !self.state.isLevelComplete {
                    self.state.remainingTime -= 1
                } else if self.state.remainingTime <= 0 {
                    self.failLevel()
                }
            }
    }
    
    func stopLevel() {
        timer?.cancel()
        timer = nil
        isLevelStarted = false
    }
    
    func selectItem(_ item: GameItem) {
        guard isLevelStarted && !state.isLevelComplete && !state.isRoundComplete else { 
            print("🚫 Item tap ignored - Level started: \(isLevelStarted), Complete: \(state.isLevelComplete), Round complete: \(state.isRoundComplete)")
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
        
        if isCorrect {
            // Correct answer
            print("✅ Correct unpaired item found!")
            state.foundUnpairedItems.insert(item.id)
        } else {
            // Wrong answer
            print("❌ Wrong answer!")
            state.wrongSelections.insert(item.id)
        }
        
        // Check if round is complete (all selections used or all items found)
        let allItemsFound = state.foundUnpairedItems.count == round.uniqueItems.count
        let allSelectionsUsed = state.totalSelections >= state.maxSelections
        
        if allItemsFound || allSelectionsUsed {
            print("🎯 Round complete! Found: \(state.foundUnpairedItems.count)/\(round.uniqueItems.count), Selections: \(state.totalSelections)/\(state.maxSelections)")
            state.isRoundComplete = true
            
            // Move to next round after 2 seconds to show final state
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                self.nextRound()
            }
        }
            
            // Clear feedback after 1 second but don't advance round
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.clearFeedback()
            }
    }
    
    private func clearFeedback() {
        state.selectedItemId = nil
        state.correctItemIds = []
        state.showingFeedback = false
    }
    
    func nextRound() {
        if state.currentRoundIndex + 1 < state.currentLevel.rounds.count {
            // Reset round tracking for new round
            state.currentRoundIndex += 1
            let newRound = state.currentLevel.rounds[state.currentRoundIndex]
            state.foundUnpairedItems.removeAll()
            state.wrongSelections.removeAll()
            state.totalSelections = 0
            state.maxSelections = newRound.uniqueItems.count
            state.isRoundComplete = false
            print("🔄 Starting new round \(state.currentRoundIndex + 1), \(state.maxSelections) selections allowed")
        } else {
            completeLevel()
            onLevelComplete?(state.correctAnswers)
        }
    }
    
    func completeLevel() {
        print("🎉 Level completed!")
        state.isLevelComplete = true
        stopLevel()
    }
    
    var onLevelComplete: ((Int) -> Void)?
    
    func failLevel() {
        print("❌ Level failed - time up!")
        state.isLevelComplete = true
        stopLevel()
        onLevelComplete?(state.correctAnswers)
    }
}
