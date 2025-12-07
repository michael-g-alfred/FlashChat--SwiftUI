import Foundation
import SwiftUI
import Combine

@MainActor
class NavigationManager: ObservableObject {
    @Published var path = NavigationPath()
    
    func navigateTo(_ screen: AppScreen) {
        path.append(screen)
    }
    
    func navigateToRoot() {
        path = NavigationPath()
    }
    
    func goBack() {
        if !path.isEmpty {
            path.removeLast()
        }
    }
    
    func replace(with screen: AppScreen) {
        path = NavigationPath()
        path.append(screen)
    }
}

    // MARK: - App Screens Enum
enum AppScreen: Hashable {
    case home
    case login
    case register
    case chat
}
