import SwiftUI

@main
struct DocumentScannerApp: App {
    
    init() {
        UserDefaults.standard.set(["ko-KR"], forKey: "AppleLanguages")
    }
    
    var body: some Scene {
        WindowGroup {
            MainDashboardView()
        }
    }
}