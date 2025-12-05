import Foundation
import SwiftUI

@Observable
final class AppState {
    var isLoggedIn: Bool = false

    init() {
        // Check for accessToken on startup
        self.isLoggedIn = UserDefaults.standard.string(forKey: "accessToken") != nil
    }

    func logout() {
        UserDefaults.standard.removeObject(forKey: "accessToken")
        withAnimation {
            self.isLoggedIn = false
        }
    }
}
