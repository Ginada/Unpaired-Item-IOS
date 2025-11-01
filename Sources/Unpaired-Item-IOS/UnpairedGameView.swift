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
    @Binding var level: Int
    
    public init(level: Int, completion: ((Bool) -> Void)? = nil) {
        // Allow passing a plain Int for convenience from previews and callers.
        // The view stores a Binding<Int> so wrap the passed value in a constant binding.
        self._level = Binding.constant(level)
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
                
                let currentRound = viewModel.state.currentLevel.rounds[viewModel.state.currentRoundIndex]
                if viewModel.state.currentLevel.rounds.indices.contains(viewModel.state.currentRoundIndex) {
                    let currentRound = viewModel.state.currentLevel.rounds[viewModel.state.currentRoundIndex]
                    let gridColumns = max(1, currentRound.gridSize.columns)
                    let totalItems = currentRound.items.count
                    let gridRows = (totalItems + gridColumns - 1) / gridColumns // Calculate number of rows
                    
                    // Adjust cell size based on number of rows to prevent grid from being too tall
                    let maxCellSize: CGFloat = {
                        if gridRows >= 6 {
                            return 80  // Smaller cells for 6+ rows
                        } else if gridRows >= 4 {
                            return 90  // Medium cells for 4-5 rows
                        } else {
                            return 100  // Normal cells for 1-3 rows
                        }
                    }()

                    let columns = Array(
                        repeating: GridItem(.flexible(minimum: 45, maximum: maxCellSize), spacing: 6),
                        count: gridColumns
                    )

                    // Game area - takes up remaining space
                    ZStack {
                        VStack(spacing: 8) {
                            // Items grid
                            LazyVGrid(columns: columns, spacing: 8) {
                                let items = currentRound.items
                                ForEach(Array(items.enumerated()), id: \.element.id) { pair in
                                    let index = pair.offset
                                    let item = pair.element
                                    let row = index / gridColumns
                                    let isAnimated = viewModel.state.animatedItems.contains(item.id)
                                    let itemState = getItemState(for: item)

                                    UnpairedItemView(
                                        image: Image(packageResource: item.imageName),
                                        state: itemState,
                                        isAnimated: isAnimated,
                                        animationDelay: Double(row) * 0.12,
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
                            .padding(.horizontal, 12)
                            .padding(.top, 12)
                        }
                        .frame(maxHeight: .infinity)
                        .background(Color(red: 0.9804, green: 0.9294, blue: 0.9059))
                        .cornerRadius(18)
                        .overlay(
                            RoundedRectangle(cornerRadius: 18)
                                .stroke(Color(red: 0.8627, green: 0.7843, blue: 0.7059), lineWidth: 4)
                        )
                        .padding([.leading, .trailing, .top])

                        // Header overlay with timer and instruction
                        VStack {
                            TimerView(timeRemaining: viewModel.state.remainingTime)
                            Text("Choose the unpaired item")
                                .bold()
                                .font(.system(size: 20, design: .rounded))
                                .foregroundColor(Color(hex:"E2832F"))
                                .padding(.top, 6)
                            Spacer()
                        }
                        .offset(y: -20)
                    }
                    .frame(maxWidth: 600, maxHeight: 1000)
                } else {
                    // Defensive fallback while level/round is initializing
                    VStack {
                        ProgressView()
                        Text("Preparing round...")
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding([.leading, .trailing])
            .background {
                Image("main_background_purple")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            }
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
        }.statusBarHidden()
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
    UnpairedGameView(level: 6, completion: { success in
        print("Level completed: \(success)")
    })
    .background(Color.purple)
}
