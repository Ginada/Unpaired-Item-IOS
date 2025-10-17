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
      //  GeometryReader { geometry in
       
            VStack(spacing: 0) {
                Text("Level \(level)")
                    .foregroundColor(Color.white)
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .padding(.bottom)
                RoundView(currentRound: viewModel.state.currentRoundIndex + 1, totalRounds: viewModel.state.currentLevel.rounds.count)
                    .offset(CGSize(width: 0, height: -8))
                    .zIndex(1)
                
//                // Show selections used and remaining
                let currentRound = viewModel.state.currentLevel.rounds[viewModel.state.currentRoundIndex]
//                let totalUnpaired = currentRound.uniqueItems.count
//                let remaining = viewModel.state.maxSelections - viewModel.state.totalSelections
//                
                // Use the actual grid dimensions from the round
                let gridColumns = currentRound.gridSize.columns
                
                let columns = Array(
                    repeating: GridItem(.flexible(minimum: 50, maximum: 90), spacing: 4),
                    count: gridColumns
                )
                
                // Game area - takes up remaining space
                ZStack {
                    
                    VStack(spacing: 2) {
                            LazyVGrid(columns: columns, spacing: 6) {
                                ForEach(Array(viewModel.state.currentLevel.rounds[viewModel.state.currentRoundIndex].items.enumerated()), id: \.element.id) { index, item in
                                    let row = index / gridColumns
                                    let isAnimated = viewModel.state.animatedItems.contains(item.id)
                                    let itemState = getItemState(for: item)
                                    
                                    ItemView(
                                        image: Image(packageResource: item.imageName),
                                        state: itemState,
                                        isAnimated: isAnimated,
                                        animationDelay: Double(row) * 0.15,
                                        onTap: {
                                            if !viewModel.state.isAnimatingRound {
                                                viewModel.selectItem(item)
                                            }
                                        },
                                        onAnimationComplete: {
                                            viewModel.animateItem(item.id)
                                        }
                                    )
                                    .aspectRatio(1.0, contentMode: .fit)
                                }
                            }
                            .padding(.horizontal, (50/CGFloat(columns.count)))
                            .padding(.top, 20)
                    }
                    .frame(maxHeight: .infinity)
                    .background(Color(red: 0.9804, green: 0.9294, blue: 0.9059))
                    .cornerRadius(18)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(Color(red: 0.8627, green: 0.7843, blue: 0.7059), lineWidth: 4)
                    ).padding([.leading, .trailing, .top])
                    VStack {
                        TimerView(timeRemaining: viewModel.state.remainingTime)
                        Text("Choose the unpaired item")
                            .bold()
                            .font(.system(size: 20, design: .rounded))
                            .foregroundColor(Color(hex:"E2832F"))
                            .padding(.top, 6)
                        Spacer()
                    }.offset(CGSize(width: 0, height: -20))
                }.frame(maxWidth: 500, maxHeight: 1000)
                
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding([.leading, .trailing])
            
//            .frame(maxWidth: geometry.size.width, maxHeight: geometry.size.height)
       // }
        .id("level-\(level)-round-\(viewModel.state.currentRoundIndex)-retry-\(viewModel.state.needsRetry)")  // Force view recreation when level/round changes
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
    
    private func getItemState(for item: GameItem) -> ItemState {
        // Priority order: feedback > correct > incorrect > normal
        
        // During feedback, show correct answers
        if viewModel.state.showingFeedback && viewModel.state.correctItemIds.contains(item.id) {
            return .feedback
        }
        
        // Correctly found unpaired items
        if viewModel.state.foundUnpairedItems.contains(item.id) {
            return .correct
        }
        
        // Wrong selections
        if viewModel.state.wrongSelections.contains(item.id) {
            return .incorrect
        }
        
        // Default state
        return .normal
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
    UnpairedGameView(level: 20, completion: { success in
        print("Level completed: \(success)")
    })
    .background(Color.purple)
}
