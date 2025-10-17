//
//  RoundView.swift
//  Unpaired-Item-IOS
//
//  Created by Gina Adamova on 2025-10-16.
//
import SwiftUI

struct RoundView: View {
    var currentRound: Int
    var totalRounds: Int
    
    var body: some View {
        ZStack {
            VStack{
            
            }.frame(width: 80, height: 30)
            .background(Color(hex: "7AB324"))
            .cornerRadius(18)
            .offset(CGSize(width: 0, height: 5))
            VStack{
                Text("\(currentRound)/\(totalRounds)")
                    .font(.headline)
                    .foregroundColor(Color.white)
                    
            }.frame(width: 80, height: 30)
            .background(LinearGradient(gradient: Gradient(colors: [Color(hex: "CEF69D"), Color(hex: "ABDC4D")]), startPoint: .top, endPoint: .bottom))
                .cornerRadius(18)
        }
    }
}

#Preview {
    
    RoundView(currentRound: 1, totalRounds: 5)
}


