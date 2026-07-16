import SwiftUI

@main
struct DocumentScannerApp: App {
    var body: some Scene {
        WindowGroup {
            // 앱이 켜지면 가장 먼저 보여줄 화면을 지정합니다.
            MainDashboardView()
        }
    }
}

