//
//  GameItem.swift
//  Unpaired-Item-IOS
//
//  Created by Gina Adamova on 2025-10-14.
//


struct GameItem: Identifiable, Equatable {
    let id = UUID()
    let imageName: String
    var isUnique: Bool = false
}
