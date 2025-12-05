//
//  SplashView.swift
//  YaarZoo
//
//  Created by Hardik Kolge on 05/12/25.
//
import SwiftUI

struct AnimatedSplashView: View {
    @Binding var isActive: Bool
    @State private var startAnimation = false
    
    // Exact Brand Colors
    let brandRed = Color(red: 238/255, green: 65/255, blue: 85/255)
    
    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let halfWidth = width / 2
            
            ZStack {
                // Background container ensures no whitespace during bounce
                Color.white.ignoresSafeArea()
                
                HStack(spacing: 0) {
                    // LEFT PANEL (White Background + Red Text)
                    ZStack(alignment: .trailing) {
                        Color.white
                        
                        Text("YAAR")
                            .font(.system(size: 55, weight: .heavy, design: .rounded))
                            .foregroundColor(brandRed)
                            .padding(.trailing, 2)
                    }
                    .frame(width: halfWidth)
                    // Animation: Slide from Left (-width) to Center (0)
                    .offset(x: startAnimation ? 0 : -halfWidth)
                    
                    // RIGHT PANEL (Red Background + White Text)
                    ZStack(alignment: .leading) {
                        brandRed
                        
                        Text("ZOO")
                            .font(.system(size: 55, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.leading, 2)
                    }
                    .frame(width: halfWidth)
                    // Animation: Slide from Right (+width) to Center (0)
                    .offset(x: startAnimation ? 0 : halfWidth)
                }
                .ignoresSafeArea()
            }
        }
        .onAppear {
            // 1. The "Magnetic Snap" Animation
            // Using a spring animation gives it a "heavy" physical feel when they collide
            withAnimation(.interactiveSpring(response: 0.9, dampingFraction: 0.6, blendDuration: 0.5)) {
                startAnimation = true
            }
            
            // 2. Wait 2.5 seconds, then transition to Home
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                withAnimation(.easeOut(duration: 0.3)) {
                    isActive = true
                }
            }
        }
    }
}

#Preview{
    @Previewable @State var isActive = false
    AnimatedSplashView(isActive: $isActive)
}
