import Foundation
import Vision
import UIKit

struct OnDeviceService {
    
    // 비동기(async) 방식으로 이미지를 분석하고 텍스트를 추출하는 함수
    static func extractText(from image: UIImage) async throws -> String {
        // UIImage를 Vision이 이해할 수 있는 CGImage로 변환
        guard let cgImage = image.cgImage else {
            throw NSError(domain: "ImageError", code: 0, userInfo: [NSLocalizedDescriptionKey: "이미지 변환에 실패했습니다."])
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            // 텍스트 인식 요청(Request) 생성
            let request = VNRecognizeTextRequest { request, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                guard let observations = request.results as? [VNRecognizedTextObservation] else {
                    continuation.resume(returning: "인식된 텍스트가 없습니다.")
                    return
                }
                
                // 인식된 텍스트들의 조각을 모아서 줄바꿈(\n)으로 연결
                let recognizedText = observations.compactMap { observation in
                    observation.topCandidates(1).first?.string
                }.joined(separator: "\n")
                
                continuation.resume(returning: recognizedText)
            }
            
            // 정확도 우선 모드 및 한글/영문 인식 설정
            request.recognitionLevel = .accurate
            request.recognitionLanguages = ["ko-KR", "en-US"]
            
            // 이미지 핸들러 생성 및 요청 실행
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}

