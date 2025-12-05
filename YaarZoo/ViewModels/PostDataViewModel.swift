import Foundation
import SwiftUI
import AVKit
import Combine

class PostDataViewModel: ObservableObject {
    @Published var postData: PostModel?
    
    func fetchPostData(postID: String, addView: Bool) {
        print("🟡 [API Call] fetchPostData called for postID: \(postID), addView: \(addView)")
        guard let accessToken = UserDefaults.standard.string(forKey: "accessToken") else {
            print("🔴 [ERROR] Access token not found.")
            return
        }
//        let accessToken = "b563fd7541815fdf149600a6caf57a5aa1472fbfcab384221da65cc4b8b2ed099092ef4094866265e105b88b3e1ac23ec811a708cd7edebf"
        let urlString = "https://yaarzoo.com/api/get-post-data?access_token=\(accessToken)"
        
        guard let url = URL(string: urlString) else {
            print("🔴 [ERROR] Invalid URL for post data")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        let params = [
            "server_key": "889e074a1847d2374cf2f98518e412a9",
            "fetch": "post_data",
            "post_id": postID,
            "add_view": addView ? "1" : "0"
        ]
        
        for (key, value) in params {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(value)\r\n".data(using: .utf8)!)
        }
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("🔴 [ERROR] fetchPostData API call failed: \(error.localizedDescription)")
                    return
                }
                if let data = data {
                    if let jsonString = String(data: data, encoding: .utf8) {
                        print("🔍 [RAW RESPONSE] PostID \(postID): \(jsonString)")
                    }

                    do {
                        let decodedResponse = try JSONDecoder().decode(PostDataResponse.self, from: data)
                        self?.postData = decodedResponse.postData
                        print("🟢 [SUCCESS] fetchPostData for postID: \(postID) successful. Post views: \(decodedResponse.postData.videoViews ?? "")")
                    } catch {
                        print("🔴 [DECODING ERROR] Post Data for postID: \(postID): \(error)")
                    }
                }
            }
        }.resume()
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
                        self.postData?.isLiked?.toggle()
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
}
