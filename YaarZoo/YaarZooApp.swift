//
//  YaarZooApp.swift
//  YaarZoo
//
//  Created by Hardik Kolge on 04/12/25.
//

import SwiftUI
import Combine

@main
struct YaarZooApp: App {
    @State private var appState = AppState()
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(appState)
        }
    }
}
