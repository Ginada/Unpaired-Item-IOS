//
//  GameRound.swift
//  Unpaired-Item-IOS
//
//  Created by Gina Adamova on 2025-10-14.
//


public struct GameRound {
    let items: [GameItem]
    let uniqueItems: [GameItem]
    let gridSize: (columns: Int, rows: Int)
    
    // Backward compatibility - returns the first unique item
    var uniqueItem: GameItem {
        return uniqueItems.first!
    }
}
