//
//  ContentView.swift
//  YaarZoo
//
//  Created by Hardik Kolge on 04/12/25.
//

import SwiftUI

struct ContentView: View {
    @State private var isActive = false
    @Environment(AppState.self) private var appState

    var body: some View {
        if isActive {
            if appState.isLoggedIn {
                MainContainerView()
            } else {
                LoginView()
            }
        } else {
            AnimatedSplashView(isActive: $isActive)
        }
    }
}

#Preview {
    ContentView()
}
