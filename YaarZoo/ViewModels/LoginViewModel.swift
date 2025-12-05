import Foundation
import Combine

class LoginViewModel: ObservableObject {
    @Published var username: String = ""
    @Published var password: String = ""
    @Published var rememberMe: Bool = true
    
    @Published var errorMessage: String? = nil
    @Published var isLoading: Bool = false
    @Published var isShowingRegistration: Bool = false
    
    @Published var isLoggedIn: Bool = false
    
    func validateInputs() -> Bool {
        var isValid = true
        var newError: String? = nil

        if username.trimmingCharacters(in: .whitespaces).isEmpty {
            newError = "Username cannot be empty"
            isValid = false
        } else if password.trimmingCharacters(in: .whitespaces).isEmpty {
            newError = "Password cannot be empty"
            isValid = false
        } else if password.count <= 6 {
            newError = "Password must be more than 6 characters"
            isValid = false
        }

        errorMessage = newError
        
        return isValid
    }
    
    func performLogin() {
        guard validateInputs() else {
            isLoading = false
            return
        }

        errorMessage = nil
        isLoading = true

        let url = URL(string: "https://yaarzoo.com/api/auth")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.setValue("_us=1764918940; PHPSESSID=c508b8ae5ab0d141e95d55f23b0e8aab; _us=1764895670; ad-con=%7B%26quot%3Bdate%26quot%3B%3A%26quot%3B2025-12-04%26quot%3B%2C%26quot%3Bads%26quot%3B%3A%5B%5D%7D; mode=day; src=1", forHTTPHeaderField: "Cookie")

        var body = Data()

        let loginUsername = username
        let loginPassword = password

        let parameters = [
            "server_key": "889e074a1847d2374cf2f98518e412a9",
            "username": loginUsername,
            "password": loginPassword,
            "device_type": "phone"
        ]

        for (key, value) in parameters {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(value)\r\n".data(using: .utf8)!)
        }
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                self.isLoading = false
                if let error = error {
                    self.errorMessage = "Network error: \(error.localizedDescription)"
                    return
                }

                guard let data = data else {
                    self.errorMessage = "No data received from server."
                    return
                }

                do {
                    let successResponse = try JSONDecoder().decode(LoginSuccessResponse.self, from: data)
                    if successResponse.api_status == 200 {
                        
                        UserDefaults.standard.set(successResponse.access_token, forKey: "accessToken")
                        self.isLoggedIn = true
                        return
                    }
                } catch {
                     print("Could not decode success response: \(error)")
                }

                do {
                    let errorResponse = try JSONDecoder().decode(LoginAPIResponse.self, from: data)
                    if errorResponse.api_status == "400" {
                        if let apiError = errorResponse.errors {
                            self.errorMessage = "Enter valid Username or Password."
                        } else {
                            self.errorMessage = "An unknown API error occurred."
                        }
                    } else {
                        if let apiError = errorResponse.errors {
                            self.errorMessage = apiError.error_text
                        } else {
                            self.errorMessage = "An unknown API error occurred."
                        }
                    }
                } catch {
                    self.errorMessage = "Failed to understand server response."
                    if let responseString = String(data: data, encoding: .utf8) {
                        print("Unrecognized server response: \(responseString)")
                    }
                }
            }
        }.resume()
    }
}
