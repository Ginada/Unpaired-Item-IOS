//
//  GameEvent.swift
//  Unpaired-Item-IOS
//
//  Created by Gina Adamova on 2025-10-17.
//

import Foundation

// MARK: - Game Event Types
enum GameEventType: String, CaseIterable {
    case unpairedSelectCorrect = "unpaired_select_correct"
    case unpairedSelectWrong = "unpaired_select_wrong"
    case levelComplete = "unpaired_level_complete"
    case levelFailed = "unpaired_level_failed"
    case roundComplete = "unpaired_round_complete"
    case roundFailed = "unpaired_round_failed"
    case startChallenge = "unpaired_start_challenge"
    case showUnpairedChallengesView = "unpaired_show_challenges_view"
    
}

// MARK: - Game Event Structure
struct GameEvent {
    let type: GameEventType
    let timestamp: Date
    let level: Int
    let round: Int
    let metadata: [String: Any]
    
    init(type: GameEventType, level: Int, round: Int, metadata: [String: Any] = [:]) {
        self.type = type
        self.timestamp = Date()
        self.level = level
        self.round = round
        self.metadata = metadata
    }
}

// MARK: - Game Event Manager
@MainActor
class GameEventManager: ObservableObject {
    static let shared = GameEventManager()
    
    @Published var events: [GameEvent] = []
    
    private init() {}
    
    func logEvent(_ type: GameEventType, level: Int, round: Int, metadata: [String: Any] = [:]) {
        let event = GameEvent(type: type, level: level, round: round, metadata: metadata)
        events.append(event)
        
        // Print event for debugging
        print("🎯 Event: \(type.rawValue) - Level \(level), Round \(round)")
        if !metadata.isEmpty {
            print("   Metadata: \(metadata)")
        }
        
        // Here you could add analytics tracking, logging to file, etc.
        // For example: Analytics.track(event.type.rawValue, parameters: event.metadata)
    }
    
    func getEvents(ofType type: GameEventType) -> [GameEvent] {
        return events.filter { $0.type == type }
    }
    
    func clearEvents() {
        events.removeAll()
    }
}
