import SwiftUI
import AVKit
import Combine

class PostsViewModel: ObservableObject {
    @Published var posts: [PostModel] = []
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
    
    func fetchPosts() {
        print("🟢 [STEP 1] fetchPosts() called")
        self.isLoading = true
        self.errorMessage = nil
        guard let accessToken = UserDefaults.standard.string(forKey: "accessToken") else {
            print("🔴 [ERROR] Access token not found.")
            return
        }
//        let accessToken = "b563fd7541815fdf149600a6caf57a5aa1472fbfcab384221da65cc4b8b2ed099092ef4094866265e105b88b3e1ac23ec811a708cd7edebf"
        print("🟢 [STEP 2] Using Access Token: \(accessToken)")
        
        let urlString = "https://yaarzoo.com/api/posts?access_token=\(accessToken)"
        guard let url = URL(string: urlString) else {
            print("🔴 [ERROR] Invalid URL")
            self.isLoading = false
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.setValue("_us=1764922632; PHPSESSID=c508b8ae5ab0d141e95d55f23b0e8aab; mode=day; src=1", forHTTPHeaderField: "Cookie")
        
        var body = Data()
        let params = [
            "server_key": "889e074a1847d2374cf2f98518e412a9",
            "type": "get_news_feed",
            "limit": "10",
            "filter": "1"
        ]
        
        for (key, value) in params {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(value)\r\n".data(using: .utf8)!)
        }
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body
        
        print("🟢 [STEP 3] Sending Network Request...")
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    print("🔴 [ERROR] Transport Error: \(error.localizedDescription)")
                    self?.errorMessage = error.localizedDescription
                    return
                }
                
                if let httpResponse = response as? HTTPURLResponse {
                    print("🔵 [DEBUG] HTTP Status Code: \(httpResponse.statusCode)")
                    if httpResponse.statusCode != 200 {
                        print("🔴 [ERROR] Server returned non-200 status code.")
                    }
                }
                
                guard let data = data else {
                    print("🔴 [ERROR] Data is nil")
                    return
                }
                
                let rawString = String(data: data, encoding: .utf8) ?? "Could not decode data to string"
                print("🔵 [DEBUG] Raw JSON Response from Server: \n\(rawString)")
                
                do {
                    let decoder = JSONDecoder()
                    
                    let decodedResponse = try decoder.decode(APIResponse.self, from: data)
                    
                    print("🟢 [STEP 4] Decoding Successful!")
                    print("🟢 [DEBUG] Found \(decodedResponse.data.count) posts")
                    
                    if decodedResponse.data.isEmpty {
                        print("⚠️ [WARNING] The decoding worked, but the 'data' array is empty.")
                    }
                    
                    self?.posts = decodedResponse.data
                    
                } catch let DecodingError.dataCorrupted(context) {
                    print("🔴 [DECODING ERROR] Data corrupted: \(context)")
                } catch let DecodingError.keyNotFound(key, context) {
                    print("🔴 [DECODING ERROR] Key '\(key)' not found: \(context.debugDescription)")
                    print("codingPath: \(context.codingPath)")
                } catch let DecodingError.valueNotFound(value, context) {
                    print("🔴 [DECODING ERROR] Value '\(value)' not found: \(context.debugDescription)")
                    print("codingPath: \(context.codingPath)")
                } catch let DecodingError.typeMismatch(type, context) {
                    print("🔴 [DECODING ERROR] Type '\(type)' mismatch: \(context.debugDescription)")
                    print("codingPath: \(context.codingPath)")
                } catch {
                    print("🔴 [DECODING ERROR] Unknown error: \(error)")
                }
            }
        }.resume()
    }
}
