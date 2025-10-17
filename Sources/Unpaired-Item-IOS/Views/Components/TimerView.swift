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
        ZStack {
            HStack {
            }.frame(width: 240, height: 60)
                .background(Color(hex:"207F85"))
                .cornerRadius(16)
                .offset(CGSize(width: 0, height: 10))
            HStack {
                Image(packageResource: "clock-ico.png")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40, height: 40)
                    .foregroundColor(.white)
                Text(formattedTime)
                    .font(.system(size: 28, design: .rounded))
                    .fontWeight(.black)
                    .foregroundColor(.white)
                    .padding(8)
            }.frame(width: 240, height: 60)
                .background(LinearGradient(colors: [Color(hex: "52EEF0"), Color(hex: "3CBABF")], startPoint: .top, endPoint: .bottom))
                .cornerRadius(16)
        }
    }
    
    private var formattedTime: String {
        let totalSeconds = Int(timeRemaining)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

#Preview {
    TimerView(timeRemaining: 75)
}

