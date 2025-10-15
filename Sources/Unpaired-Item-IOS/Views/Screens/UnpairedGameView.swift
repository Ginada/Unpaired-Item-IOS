//
//  GameView.swift
//  Unpaired-Item-IOS
//
//  Created by Gina Adamova on 2025-10-14.
//

import SwiftUI

public struct UnpairedGameView: View {
    
    @StateObject var viewModel: GameViewModel
    var completion: ((Bool) -> Void)?
    let level: Int
    
    public init(level: Int, completion: ((Bool) -> Void)? = nil) {
        self.level = level
        let generatedLevel = LevelGenerator.generateLevel(level)
        let vm = GameViewModel(level: generatedLevel)
        _viewModel = StateObject(wrappedValue: vm)
        self.completion = completion
    }
    
    public var body: some View {
        VStack {
            TimerView(timeRemaining: viewModel.state.remainingTime)
            Text("Round \(viewModel.state.currentRoundIndex+1)/\(viewModel.state.currentLevel.rounds.count)")
            
            // Show selections used and remaining
            let currentRound = viewModel.state.currentLevel.rounds[viewModel.state.currentRoundIndex]
           
            let totalUnpaired = currentRound.uniqueItems.count
            let remaining = viewModel.state.maxSelections - viewModel.state.totalSelections
            
            Text("Selections: \(viewModel.state.totalSelections)/\(viewModel.state.maxSelections) | Found: \(viewModel.state.foundUnpairedItems.count)/\(totalUnpaired)")
                .font(.caption)
                .foregroundColor(.secondary)
            
            // Use the actual grid dimensions from the round
            let gridColumns = currentRound.gridSize.columns
            
            let columns = Array(
                repeating: GridItem(.flexible(), spacing: 12),
                count: gridColumns
            )

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(viewModel.state.currentLevel.rounds[viewModel.state.currentRoundIndex].items) { item in
                    Image(packageResource: item.imageName)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(minWidth: 60, minHeight: 60)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(borderColor(for: item), lineWidth: 4)
                                .opacity(shouldShowBorder(for: item) ? 1 : 0)
                        )
                        .onTapGesture {
                            viewModel.selectItem(item)
                        }
                }
            }
        }
        .padding()
        .id("level-\(level)")  // Force view recreation when level changes
        .onAppear {
            print("🎯 UnpairedGameView appeared for level \(level)")
            viewModel.onLevelComplete = completion
            viewModel.startLevel()  // Start the level explicitly
        }
        .onDisappear {
            print("👋 UnpairedGameView disappeared")
            viewModel.stopLevel()  // Clean up when view disappears
        }
    }
    
    private func shouldShowBorder(for item: GameItem) -> Bool {
        // Show border for selected items (correct or wrong) or during feedback showing correct answers
        return viewModel.state.foundUnpairedItems.contains(item.id) ||
               viewModel.state.wrongSelections.contains(item.id) ||
               (viewModel.state.showingFeedback && viewModel.state.correctItemIds.contains(item.id))
    }
    
    private func borderColor(for item: GameItem) -> Color {
        // During feedback, show correct answers in green
        if viewModel.state.showingFeedback && viewModel.state.correctItemIds.contains(item.id) {
            return .green
        }
        
        // Green border for correctly found unpaired items
        if viewModel.state.foundUnpairedItems.contains(item.id) {
            return .green
        }
        
        // Red border for wrong selections
        if viewModel.state.wrongSelections.contains(item.id) {
            return .red
        }
        
        return .clear
    }
    
    private func calculateColumnsFromItems(_ itemCount: Int) -> Int {
        // Find the best column count that respects our grid rules:
        // 1. Minimum 3 cells per row (when possible)
        // 2. Prefer reasonable grid proportions
        
        // For 3 items (level 1): should be 3×1 (3 columns, 1 row)
        if itemCount == 3 {
            return 3
        }
        
        // For other counts, find factors that make sense
        var bestColumns = 1
        var bestScore = 0
        
        for columns in 1...min(itemCount, 5) {
            let rows = itemCount / columns
            if itemCount % columns == 0 { // Only perfect rectangles
                var score = 0
                
                // Prefer grids with at least 3 columns when possible
                if columns >= 3 { score += 10 }
                
                // Prefer more balanced grids (avoid very long/thin grids)
                let ratio = Double(max(columns, rows)) / Double(min(columns, rows))
                if ratio <= 2.0 { score += 5 }
                if ratio <= 1.5 { score += 3 }
                
                // Slightly prefer more columns for readability
                score += columns
                
                if score > bestScore {
                    bestScore = score
                    bestColumns = columns
                }
            }
        }
        
        return max(1, bestColumns)
    }
}

#Preview {
    UnpairedGameView(level: 4, completion: { success in
        print("Level completed: \(success)")
    })
}
