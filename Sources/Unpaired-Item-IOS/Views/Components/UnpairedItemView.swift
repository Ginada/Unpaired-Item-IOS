//
//  ItemView.swift
//  Unpaired-Item-IOS
//
//  Created by Gina Adamova on 2025-10-16.
//

import SwiftUI

enum ItemState {
    case normal          // Default state - no highlighting
    case correct         // Correctly found unpaired item - green border
    case incorrect       // Wrong selection - red border
    case feedback        // Showing correct answer during feedback - green border
}

struct UnpairedItemView: View {
    let image: Image
    let state: ItemState
    let isAnimated: Bool
    let animationDelay: Double
    let onTap: () -> Void
    let onAnimationComplete: () -> Void
    
    init(
        image: Image,
        state: ItemState = .normal,
        isAnimated: Bool = false,
        animationDelay: Double = 0,
        onTap: @escaping () -> Void = {},
        onAnimationComplete: @escaping () -> Void = {}
    ) {
        self.image = image
        self.state = state
        self.isAnimated = isAnimated
        self.animationDelay = animationDelay
        self.onTap = onTap
        self.onAnimationComplete = onAnimationComplete
    }
    
    var body: some View {
        ZStack {
            
            VStack {
                Color(red: 0.7725, green: 0.6784, blue: 0.5843)
            }.frame(maxWidth: .infinity)
                .cornerRadius(12)
                .offset(CGSize(width: 0, height: 4))
            VStack {
                backgroundGradient
            }.frame(maxWidth: .infinity)
                .cornerRadius(12)
               
            VStack {
                image
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: 60, maxHeight: 60)
                    .padding(8)
            }.overlay {
                // Icon overlay - check or cross
                if let icon = iconOverlay {
                    VStack {
                        Spacer()
                        icon
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 24, height: 24)
                            .foregroundColor(.white)
                            .padding(8)
                    }
                }
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(borderColor, lineWidth: 4)
                .opacity(shouldShowBorder ? 1 : 0)
        )
        .scaleEffect(isAnimated ? 1.0 : 0.1)
        .opacity(isAnimated ? 1.0 : 0.0)
        .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(animationDelay), value: isAnimated)
        .onTapGesture {
            onTap()
        }
        .onAppear {
            if !isAnimated {
                DispatchQueue.main.asyncAfter(deadline: .now() + animationDelay) {
                    onAnimationComplete()
                }
            }
        }
    }
    
    private var shouldShowBorder: Bool {
        switch state {
        case .normal:
            return false
        case .correct, .incorrect, .feedback:
            return true
        }
    }
    
    private var shouldShowIcon: Bool {
        switch state {
        case .normal, .feedback:
            return false
        case .correct, .incorrect:
            return true
        }
    }
    
    private var iconOverlay: Image? {
        switch state {
        case .correct:
            return Image("check-green-ico")
        case .incorrect:
            return Image(packageResource: "cross-ico")
        default:
            return nil
        }
    }
    
    private var borderColor: Color {
        switch state {
        case .normal:
            return .clear
        case .correct, .feedback:
            return Color(hex: "EAC74C")
        case .incorrect:
            return Color(hex: "B7391D")
        }
    }
    
    private var backgroundGradient: LinearGradient {
        switch state {
        case .normal:
            // Default beige gradient
            return LinearGradient(
                gradient: Gradient(colors: [Color(hex: "C5AD95"), Color(hex: "EBDECB")]),
                startPoint: .top,
                endPoint: .bottom
            )
        case .correct, .feedback:
            // Green gradient for correct selections
            return LinearGradient(
                gradient: Gradient(colors: [Color(hex: "FFEA7C"), Color(hex: "FFE144")]),
                startPoint: .top,
                endPoint: .bottom
            )
        case .incorrect:
            // Red gradient for incorrect selections
            return LinearGradient(
                gradient: Gradient(colors: [Color(hex: "EE755B"), Color(hex: "FD3E15")]),
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }
}

#Preview {
    UnpairedItemView(image: Image(systemName: "star"), state: .correct, isAnimated: true)
        .frame(width: 80, height: 80)
}
