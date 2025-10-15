//
//  TimerView.swift
//  Unpaired-Item-IOS
//
//  Created by Gina Adamova on 2025-10-14.
//


import SwiftUI

struct TimerView: View {
    let timeRemaining: TimeInterval

    var body: some View {
        Text("\(Int(timeRemaining))s")
            .font(.title)
            .fontWeight(.bold)
            .padding(8)
            .background(
                Capsule()
                    .fill(Color.black.opacity(0.1))
            )
    }
}