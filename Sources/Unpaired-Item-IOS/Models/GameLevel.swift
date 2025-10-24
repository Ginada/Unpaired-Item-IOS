//
//  GameLevel.swift
//  Unpaired-Item-IOS
//
//  Created by Gina Adamova on 2025-10-14.
//


public struct GameLevel {
    let levelNumber: Int
    var rounds: [GameRound]
    let gridSize: (columns: Int, rows: Int)
    let timeLimit: TimeInterval
}
