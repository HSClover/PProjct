import Foundation
import UIKit

struct ScannedPage: Identifiable, Equatable {
    let id = UUID()
    let image: UIImage
    
    static func == (lhs: ScannedPage, rhs: ScannedPage) -> Bool {
        lhs.id == rhs.id
    }
}

enum HandwritingMode: String, CaseIterable, Identifiable {
    case preserve = "반영"
    case replaceWithFont = "미반영"
    
    var id: String { self.rawValue }
}

enum ExportFormat: String, CaseIterable, Identifiable {
    case png = "PNG"
    case svg = "SVG"
    case pdf = "PDF"
    case txt = "TXT"
    
    var id: String { self.rawValue }
}

struct ScanSettings {
    var handwritingMode: HandwritingMode = .preserve
    var format: ExportFormat = .png
    var removeLines: Bool = true
    var isOnDeviceMode: Bool = false
    
    var selectedFont: String = ""
    var availableFonts: [String] = []
    
    init() {
        self.availableFonts = ScanSettings.loadAvailableFonts()
        if let firstFont = availableFonts.first {
            self.selectedFont = firstFont
        } else {
            // 추후에 폴더 추가 해야함
            self.selectedFont = "시스템 기본 폰트"
            self.availableFonts = ["시스템 기본 폰트"]
        }
    }
    
    static func loadAvailableFonts() -> [String] {
        var fontNames: [String] = []
        let extensions = ["ttf", "otf"]
        
        for ext in extensions {
            if let urls = Bundle.main.urls(forResourcesWithExtension: ext, subdirectory: "Fonts") {
                fontNames += urls.map { $0.deletingPathExtension().lastPathComponent }
            } else if let urls = Bundle.main.urls(forResourcesWithExtension: ext, subdirectory: nil) {
                fontNames += urls.map { $0.deletingPathExtension().lastPathComponent }
            }
        }
        return Array(Set(fontNames)).sorted()
    }
}
