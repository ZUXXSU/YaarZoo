import Foundation
import Combine

class PostCardViewModel: ObservableObject {
    @Published var post: PostModel
    @Published var isLiked: Bool
    @Published var commentText: String = ""
    
    init(post: PostModel) {
        self.post = post
        self.isLiked = post.isLiked ?? post.reaction?.isReacted ?? false
    }
    
    func likePost(postID: String, completion: @escaping (Bool) -> Void) {
        print("🟡 [API Call] likePost called for postID: \(postID)")
        guard let accessToken = UserDefaults.standard.string(forKey: "accessToken") else {
            print("🔴 [ERROR] Access token not found.")
            return
        }
//        let accessToken = "b563fd7541815fdf149600a6caf57a5aa1472fbfcab384221da65cc4b8b2ed099092ef4094866265e105b88b3e1ac23ec811a708cd7edebf"
        let urlString = "https://yaarzoo.com/api/post-actions?access_token=\(accessToken)"
        
        guard let url = URL(string: urlString) else {
            print("🔴 [ERROR] Invalid URL for like action")
            completion(false)
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        let params = [
            "server_key": "889e074a1847d2374cf2f98518e412a9",
            "post_id": postID,
            "action": "reaction",
            "reaction": "Like"
        ]
        
        for (key, value) in params {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(value)\r\n".data(using: .utf8)!)
        }
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("🔴 [ERROR] likePost API call failed: \(error.localizedDescription)")
                    completion(false)
                    return
                }
                if let data = data {
                    if let json = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                       let apiStatus = json["api_status"] as? Int,
                       apiStatus == 200 {
                        print("🟢 [SUCCESS] likePost for postID: \(postID) successful")
                        self.isLiked.toggle()
                        completion(true)
                    } else {
                        let rawString = String(data: data, encoding: .utf8) ?? "N/A"
                        print("🔴 [ERROR] likePost for postID: \(postID) failed. Response: \(rawString)")
                        completion(false)
                    }
                } else {
                    print("🔴 [ERROR] likePost for postID: \(postID) failed: No data received.")
                    completion(false)
                }
            }
        }.resume()
    }

    func postComment() {
        guard !commentText.isEmpty else { return }
        postComment(postID: post.postID, text: commentText) { result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    self.commentText = ""
                case .failure(let error):
                    print("Error posting comment: \(error.localizedDescription)")
                }
            }
        }
    }
    
    func postComment(postID: String, text: String, completion: @escaping (Result<CommentResponse, Error>) -> Void) {
        guard let accessToken = UserDefaults.standard.string(forKey: "accessToken") else {
            print("🔴 [ERROR] Access token not found.")
            completion(.failure(APIError.noAccessToken))
            return
        }

        let urlString = "https://yaarzoo.com/api/comments?access_token=\(accessToken)"
        guard let url = URL(string: urlString) else {
            print("🔴 [ERROR] Invalid URL for post comment")
            completion(.failure(APIError.invalidURL))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()
        let params: [String: String] = [
            "server_key": "889e074a1847d2374cf2f98518e412a9",
            "type": "create",
            "text": text,
            "post_id": postID
        ]

        for (key, value) in params {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(value)\r\n".data(using: .utf8)!)
        }
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("🔴 [ERROR] Post comment API call failed: \(error.localizedDescription)")
                completion(.failure(error))
                return
            }

            guard let data = data else {
                print("🔴 [ERROR] No data received from post comment API")
                completion(.failure(APIError.noData))
                return
            }
            
            // For debugging: print raw response
            if let jsonString = String(data: data, encoding: .utf8) {
                print("🔍 [RAW RESPONSE] Post Comment: \(jsonString)")
            }

            do {
                let decodedResponse = try JSONDecoder().decode(CommentAPIResponse.self, from: data)
                if decodedResponse.apiStatus == 200 {
                    completion(.success(decodedResponse.data))
                    print("🟢 [SUCCESS] Post comment for postID: \(postID) successful.")
                } else {
                    print("🔴 [API ERROR] Post comment API returned status \(decodedResponse.apiStatus)")
                    completion(.failure(APIError.apiError(statusCode: decodedResponse.apiStatus)))
                }
            } catch {
                print("🔴 [DECODING ERROR] Post Comment: \(error)")
                completion(.failure(error))
            }
        }.resume()
    }
}
