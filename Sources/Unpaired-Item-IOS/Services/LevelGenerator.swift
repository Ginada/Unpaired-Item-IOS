//
//  LevelGenerator.swift
//  Unpaired-Item-IOS
//
//  Created by Gina Adamova on 2025-10-14.
//

private let allItemImages: [String] = [
    "lipstick", "brush", "palette", "pencil", "powder", "blush",
    "mirror", "scissors", "comb", "mascara", "eyeliner", "foundation",
]

struct LevelGenerator {
    static func generateLevel(_ number: Int) -> GameLevel {
        let levelSpans = getLevelSpans(for: number)
        
        // Generate 3 different rounds with random grid sizes within the level spans
        let rounds: [GameRound] = (0..<3).map { roundIndex in
            let randomGrid = generateRandomVerticalGrid(from: levelSpans)
            print("📐 Level \(number), Round \(roundIndex + 1): \(randomGrid.columns)×\(randomGrid.rows)")
            return generateRound(grid: randomGrid, gridSize: randomGrid)
        }
        
        // Use the first round's grid as the reference grid size for the level
        // (This is mainly for backwards compatibility, each round actually has its own size)
        let referenceGrid = rounds.first?.items.count == 9 ? (columns: 3, rows: 3) : (columns: 3, rows: 4)
        
        // Calculate time limit based on level complexity
        let timeLimit = calculateLevelTimeLimit(for: number, spans: levelSpans)
        
        return GameLevel(
            levelNumber: number,
            rounds: rounds,
            gridSize: referenceGrid, // This might need updating in GameLevel model later
            timeLimit: timeLimit
        )
    }
    
    private static func getLevelSpans(for level: Int) -> (columnSpan: ClosedRange<Int>, rowSpan: ClosedRange<Int>, baseTimeRange: (min: Double, max: Double)) {
        switch level {
        case 1:
            // Tutorial: Fixed 3×1 (horizontal - 3 columns, 1 row = minimum 3 cells per row)
            return (columnSpan: 3...3, rowSpan: 1...1, baseTimeRange: (min: 30, max: 30))
        case 2:
            // Tutorial: Fixed 3×3 
            return (columnSpan: 3...3, rowSpan: 3...3, baseTimeRange: (min: 40, max: 40))
        case 3:
            // Tutorial: Fixed 3×3
            return (columnSpan: 3...3, rowSpan: 3...3, baseTimeRange: (min: 35, max: 35))
        case 4...8:
            // Early levels: Minimum 3×3, small variations
            return (columnSpan: 3...4, rowSpan: 3...4, baseTimeRange: (min: 30, max: 45))
        case 9...15:
            // Beginning intermediate: Slightly larger grids
            return (columnSpan: 3...4, rowSpan: 3...5, baseTimeRange: (min: 28, max: 48))
        case 16...25:
            // Intermediate: More variation
            return (columnSpan: 2...4, rowSpan: 5...8, baseTimeRange: (min: 25, max: 52))
        case 26...40:
            // Advanced: Larger grids
            return (columnSpan: 3...4, rowSpan: 6...9, baseTimeRange: (min: 22, max: 55))
        case 41...60:
            // Expert: Large variations
            return (columnSpan: 3...5, rowSpan: 8...12, baseTimeRange: (min: 18, max: 58))
        default:
            // Master levels: Maximum difficulty
            return (columnSpan: 4...5, rowSpan: 10...15, baseTimeRange: (min: 15, max: 60))
        }
    }
    
    private static func generateRandomVerticalGrid(from spans: (columnSpan: ClosedRange<Int>, rowSpan: ClosedRange<Int>, baseTimeRange: (min: Double, max: Double))) -> (columns: Int, rows: Int) {
        let columns = spans.columnSpan.randomElement()!
        let rows = spans.rowSpan.randomElement()!
        
        // Ensure minimum 3×3 for non-tutorial levels
        let adjustedColumns = max(columns, 3)
        let adjustedRows = max(rows, 3)
        
        // Ensure grid is vertical (rows >= columns) for non-tutorial levels
        let finalColumns: Int
        let finalRows: Int
        
        if adjustedRows < adjustedColumns {
            // Grid would be horizontal - flip it to make vertical
            finalColumns = adjustedRows
            finalRows = adjustedColumns
            print("🔄 Flipped to vertical: \(adjustedColumns)×\(adjustedRows) → \(finalColumns)×\(finalRows)")
        } else {
            // Grid is already vertical or square
            finalColumns = adjustedColumns
            finalRows = adjustedRows
            print("✅ Already vertical: \(finalColumns)×\(finalRows)")
        }
        
        print("🎲 Generated grid: \(finalColumns)×\(finalRows) (from spans C:\(spans.columnSpan), R:\(spans.rowSpan))")
        
        return (columns: finalColumns, rows: finalRows)
    }
    
    private static func calculateLevelTimeLimit(for level: Int, spans: (columnSpan: ClosedRange<Int>, rowSpan: ClosedRange<Int>, baseTimeRange: (min: Double, max: Double))) -> TimeInterval {
        // Calculate average complexity for this level range
        let avgColumns = Double(spans.columnSpan.lowerBound + spans.columnSpan.upperBound) / 2.0
        let avgRows = Double(spans.rowSpan.lowerBound + spans.rowSpan.upperBound) / 2.0
        let avgCells = avgColumns * avgRows
        
        // Scale time based on average complexity
        let cellComplexity = min(max((avgCells - 3.0) / (75.0 - 3.0), 0.0), 1.0)
        let timeRange = spans.baseTimeRange.max - spans.baseTimeRange.min
        let adjustedTime = spans.baseTimeRange.min + (cellComplexity * timeRange)
        
        // Add slight randomness
        let variation = adjustedTime * 0.15
        let finalTime = adjustedTime + Double.random(in: -variation...variation)
        
        return max(15, min(60, finalTime))
    }
    

    
    
    private static func generateRound(grid: (columns: Int, rows: Int), gridSize: (columns: Int, rows: Int)) -> GameRound {
        let totalCells = grid.columns * grid.rows
        let unpairedCount = calculateUnpairedCount(totalCells: totalCells)
        let pairCount = (totalCells - unpairedCount) / 2
        
        // Ensure we have enough images - cycle through available images if needed
        let imagesNeeded = unpairedCount + pairCount
        let availableImages = allItemImages.count
        
        if imagesNeeded > availableImages {
            print("⚠️ Need \(imagesNeeded) images but only have \(availableImages). Will reuse images.")
        }
        
        // Create extended pool by cycling through images if needed
        var extendedPool = allItemImages
        while extendedPool.count < imagesNeeded {
            extendedPool.append(contentsOf: allItemImages)
        }
        extendedPool.shuffle()
        
        // Get unpaired items
        let unpairedImages = Array(extendedPool.prefix(unpairedCount))
        let remainingPool = Array(extendedPool.dropFirst(unpairedCount))
        
        // Get paired items
        let pairImages = Array(remainingPool.prefix(pairCount))
        
        // Create items array
        var items: [GameItem] = []
        
        // Add pairs
        for img in pairImages {
            items.append(GameItem(imageName: img))
            items.append(GameItem(imageName: img))
        }
        
        // Add unpaired items
        for img in unpairedImages {
            items.append(GameItem(imageName: img, isUnique: true))
        }
        
        // Verify we have the correct number of items
        assert(items.count == totalCells, "Item count mismatch: expected \(totalCells), got \(items.count)")
        
        items.shuffle()
        
        let uniqueItems = items.filter { $0.isUnique }
        return GameRound(items: items, uniqueItems: uniqueItems, gridSize: gridSize)
    }
    
    private static func calculateUnpairedCount(totalCells: Int) -> Int {
        if totalCells > 15 {
            // For grids with more than 15 cells, ensure more than 1 unpaired item
            if totalCells % 2 == 0 {
                return 2 // Even number of cells → 2 unpaired items
            } else {
                return 3 // Odd number of cells → 3 unpaired items (more than 1)
            }
        } else {
            // For smaller grids (≤15 cells)
            if totalCells % 2 == 0 {
                return 2 // Even number of cells → 2 unpaired items
            } else {
                return 1 // Odd number of cells → 1 unpaired item
            }
        }
    }
    
    static func regenerateRound(gridSize: (columns: Int, rows: Int), uniqueItemCount: Int) -> GameRound {
        print("🔄 Regenerating round with grid \(gridSize.columns)×\(gridSize.rows), \(uniqueItemCount) unpaired items")
        return generateRound(grid: gridSize, gridSize: gridSize)
    }

}
