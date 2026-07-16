import SwiftUI
import VisionKit

struct DocumentScannerView: UIViewControllerRepresentable {
    // 단일 이미지에서 고유 ID가 부여된 ScannedPage 배열(임시 큐)로 변경
    @Binding var scannedPages: [ScannedPage]
    @Environment(\.dismiss) var dismiss
    
    class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        var parent: DocumentScannerView
        
        init(parent: DocumentScannerView) {
            self.parent = parent
        }
        
        // 카메라 화면에서 사용자가 연속 촬영 후 우측 하단의 '저장'을 누르면 작동 (종료 버튼 역할)
        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
            var tempPages: [ScannedPage] = []
            
            // 촬영된 모든 페이지를 가져와 임시 배열에 담기
            for pageIndex in 0..<scan.pageCount {
                let image = scan.imageOfPage(at: pageIndex)
                tempPages.append(ScannedPage(image: image))
            }
            
            // 메인 화면의 임시 큐에 추가
            parent.scannedPages.append(contentsOf: tempPages)
            parent.dismiss()
        }
        
        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            parent.dismiss()
        }
        
        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: Error) {
            print("스캔 오류: \(error.localizedDescription)")
            parent.dismiss()
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }
    
    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let scannerViewController = VNDocumentCameraViewController()
        scannerViewController.delegate = context.coordinator
        return scannerViewController
    }
    
    func updateUIViewController(_ uiViewController: VNDocumentCameraViewController, context: Context) {}
}
