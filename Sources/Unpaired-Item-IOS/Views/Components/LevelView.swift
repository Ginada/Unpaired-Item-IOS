//
//  LevelView.swift
//  Unpaired-Item-IOS
//
//  Created by Gina Adamova on 2025-10-25.
//
import SwiftUI

struct LevelView: View {
    
    var unlocked: Bool
    var level: Int
    
    var body: some View {
        ZStack {
            VStack {
                Color(red: 0.7725, green: 0.6784, blue: 0.5843)
            }.frame(maxWidth: .infinity)
                .cornerRadius(12)
                .offset(CGSize(width: 0, height: 4))
            VStack {
                unlocked ? Color(hex: "FFE144") : Color(hex: "DFCDB7")
            }.frame(maxWidth: .infinity)
                .cornerRadius(12)
            VStack {
                Spacer()
                Text("\(level)")
                    .font(.system(size: 30, design: .rounded))
                    .fontWeight(.black)
                    .foregroundColor(.white)
                    .padding(8)
               
                    Spacer()
                HStack {
                    if unlocked {
                        Image(packageResource: "check-ico")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 20)
                            .padding(6)
                    } else {
                        Image("lock-ico")
                            .padding(6)
                    }
                }.frame(maxWidth: .infinity)
                    .background(Color.white.opacity(0.3))
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(unlocked ? Color(hex: "EFC73A") : Color(hex: "C5AD95"), lineWidth: 2)
        )
    }
}

#Preview {
    LevelView(unlocked: true, level: 5)
        .frame(width: 100, height: 120)
}
