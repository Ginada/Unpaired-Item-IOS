//
//  NotificationNames.swift
//  Unpaired-Item-IOS
//
//  Created on 2025-11-01.
//

import Foundation

extension Notification.Name {
    // Unpaired Items Game Notifications
    static let unpairedSelectCorrect = Notification.Name("unpaired_select_correct")
    static let unpairedSelectWrong = Notification.Name("unpaired_select_wrong")
    static let unpairedLevelComplete = Notification.Name("unpaired_level_complete")
    static let unpairedLevelFailed = Notification.Name("unpaired_level_failed")
    static let unpairedRoundComplete = Notification.Name("unpaired_round_complete")
    static let unpairedGameStart = Notification.Name("unpaired_game_start")
}
