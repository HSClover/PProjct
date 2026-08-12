import Foundation
import UIKit

struct NetworkService {
    static let serverURL = "http://192.168.0.119:8000/upload/"
    
    static func uploadImage(_ image: UIImage) async throws -> String {
        guard let url = URL(string: serverURL) else {
            throw URLError(.badURL)
        }
        
        // UIImage를 전송하기 좋게 JPEG 데이터로 압축
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw NSError(domain: "ImageError", code: 0, userInfo: [NSLocalizedDescriptionKey: "이미지 압축에 실패했습니다."])
        }
        
        let boundary = UUID().uuidString
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        // multipart/form-data 본문(Body) 조립
        var body = Data()
        let filename = "scanned_image.jpg"
        let mimeType = "image/jpeg"
        
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(filename)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: \(mimeType)\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        
        // 네트워크 요청 실행
        let (data, response) = try await URLSession.shared.upload(for: request, from: body)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        // 테스트용으로 서버에서 받은 JSON 응답을 문자열로 반환
        if let jsonString = String(data: data, encoding: .utf8) {
            return jsonString
        } else {
            return "응답 데이터를 디코딩할 수 없습니다."
        }
    }
}