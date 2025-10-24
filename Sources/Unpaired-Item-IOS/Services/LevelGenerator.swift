//
//  LevelGenerator.swift
//  Unpaired-Item-IOS
//
//  Created by Gina Adamova on 2025-10-14.
//


struct LevelConfig {
    static func unpairedCount(for level: Int) -> Int {
        switch level {
        case 1...3:
            return 1
        case 4...14:
            return 2
        case 15...20:
            return 3
        default:
            return 4  // Spike for levels 21+
        }
    }
}

private let allItemImages: [String] = (1...35).map { "random_item_\($0)" }

struct LevelGenerator {

    static func generateLevel(_ number: Int) -> GameLevel {
        // Generate 3 rounds with progressive grid sizes for this level
        let rounds: [GameRound] = (0..<3).map { roundIndex in
            let grid = generateGridForLevel(number, roundIndex: roundIndex)
            print("📐 Level \(number), Round \(roundIndex + 1): \(grid.columns)×\(grid.rows)")
            return generateRound(grid: grid, gridSize: grid, level: number)
        }
        
        // Use the first round's grid as the reference grid size for the level
        let referenceGrid = rounds[0].gridSize
        
        // Calculate time limit: 45s + 5s per level
        let timeLimit = calculateTimeLimit(for: number)
        
        return GameLevel(
            levelNumber: number,
            rounds: rounds,
            gridSize: referenceGrid,
            timeLimit: timeLimit
        )
    }
    
    private static func calculateTimeLimit(for level: Int) -> TimeInterval {
        // Level 1-15: 45s + 5s per level (increases)
        // Level 16+: Starts decreasing by 2s per level from level 15's time
        // Level 1: 45s, Level 2: 50s, ..., Level 15: 115s, Level 16: 113s, Level 17: 111s, etc.
        let baseTime = 45.0
        let increment = 5.0
        let decrement = 1.0
        
        let timeLimit: TimeInterval
        if level <= 15 {
            // Increasing phase: 45s + 5s per level
            timeLimit = baseTime + (Double(level - 1) * increment)
        } else {
            // Decreasing phase: Start from level 15's time and subtract 2s per level after 15
            let level15Time = baseTime + (Double(15 - 1) * increment)  // 115s
            let levelsAfter15 = level - 15
            timeLimit = level15Time - (Double(levelsAfter15) * decrement)
        }
        
        print("⏰ Level \(level) time limit: \(timeLimit)s")
        return timeLimit
    }
    
    private static func generateGridForLevel(_ level: Int, roundIndex: Int) -> (columns: Int, rows: Int) {
        // Use round index as 1-based (1, 2, 3) to match the provided function
        let round = roundIndex + 1
        
        let grid: (columns: Int, rows: Int)
        
        switch level {
        case 1:
            grid = round == 1 ? (3, 1) : (3, 3)  // Changed from (3,1) to avoid narrow grids
            return grid
        case 2:
            grid = round == 3 ? (3, 5) : (3, 3)
        case 3:
            grid = round == 1 ? (3, 3) : (3, 5)
        case 4:
            grid = round == 3 ? (3, 6) : (3, 5)
        case 5:
            grid = round == 1 ? (3, 5) : (3, 6)
        case 6:
            grid = round == 3 ? (4, 4) : (3, 6)
        case 7:
            grid = round == 1 ? (3, 6) : (4, 4)
        case 8:
            grid = round == 3 ? (4, 5) : (4, 4)
        case 9:
            grid = round == 1 ? (4, 4) : (4, 5)
        case 10:
            grid = round == 3 ? (4, 6) : (4, 5)
        case 11:
            grid = round == 1 ? (4, 5) : (4, 6)
        case 12:
            grid = round == 3 ? (5, 5) : (4, 6)
        case 13:
            grid = round == 3 ? (4, 6) : (5, 7)
        case 14:
            grid = round == 3 ? (5, 7) : (5, 5)
        case 15...16:
            grid = round == 1 ? (5, 5) : (5, 6)
        case 17...20:
            grid = round == 3 ? (6, 5) : (5, 7)
        case 21...25:
            grid = round == 3 ? (5, 6) : (5, 7)
        case 26...30:
            grid = round == 3 ? (5, 7) : (5, 8)
        case 31...35:
            grid = round == 3 ? (5, 8) : (5, 8)
        default:
            grid = (4, 5)
        }
        
        return normalizeGrid(grid)
    }
    
    private static func normalizeGrid(_ grid: (columns: Int, rows: Int)) -> (columns: Int, rows: Int) {
        if grid.rows >= grid.columns {
            return grid
        } else {
            return (columns: grid.rows, rows: grid.columns)
        }
    }
    

    
    
    private static func generateRound(grid: (columns: Int, rows: Int), gridSize: (columns: Int, rows: Int), level: Int) -> GameRound {
        let totalCells = grid.columns * grid.rows
        let unpairedCount = calculateUnpairedCount(level: level, totalCells: totalCells)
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
    
    private static func calculateUnpairedCount(level: Int, totalCells: Int) -> Int {
        // Use the clean LevelConfig structure
        let desiredUnpairedCount = LevelConfig.unpairedCount(for: level)
        
        // Check if the math works out: we need (totalCells - unpairedCount) to be even
        // so we can have an integer number of pairs
        var unpairedCount = desiredUnpairedCount
        
        if (totalCells - unpairedCount) % 2 != 0 {
            // If odd remainder, we need to adjust
            if level < 15 {
                // For levels < 15, prefer going down to 1 rather than up beyond 2
                if unpairedCount > 1 {
                    unpairedCount = desiredUnpairedCount - 1
                } else {
                    // If we're already at 1, we have to go up
                    unpairedCount = desiredUnpairedCount + 1
                }
            } else {
                // For levels >= 15, we can increase as needed
                unpairedCount = desiredUnpairedCount + 1
            }
        }
        
        let pairCount = (totalCells - unpairedCount) / 2
        print("📊 Level \(level), \(totalCells) cells → \(unpairedCount) unpaired + \(pairCount) pairs = \(unpairedCount + pairCount * 2) items")
        
        return unpairedCount
    }
    
    static func regenerateRound(gridSize: (columns: Int, rows: Int), level: Int) -> GameRound {
        print("🔄 Regenerating round with grid \(gridSize.columns)×\(gridSize.rows) for level \(level)")
        return generateRound(grid: gridSize, gridSize: gridSize, level: level)
    }

}
