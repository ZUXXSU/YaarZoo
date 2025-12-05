import Foundation
import SwiftUI
import AVKit
import Combine

struct LoginAPIResponse: Decodable {
    struct APIErrors: Decodable {
        let error_id: Int?
        let error_text: String
    }
    let api_status: String
    let errors: APIErrors?
}

struct LoginSuccessResponse: Decodable {
    let api_status: Int
    let timezone: String
    let access_token: String
    let user_id: String
    let user_platform: String
    let membership: Bool
}

struct APIResponse: Codable {
    let apiStatus: Int
    let data: [PostModel]
    
    enum CodingKeys: String, CodingKey {
        case apiStatus = "api_status"
        case data
    }
}

struct PostDataResponse: Codable {
    let apiStatus: Int
    let postData: PostModel

    enum CodingKeys: String, CodingKey {
        case apiStatus = "api_status"
        case postData = "post_data"
    }
}

struct PostModel: Codable, Identifiable {
    let id: String
    let postID: String
    let postText: String?
    let publisher: Publisher
    let postFile: String?
    let postFileThumb: String?
    let postPhoto: String?
    let time: String
    let videoViews: String?
    var isLiked: Bool? = false
    let reaction: Reaction?

    var cleanText: String {
        guard let text = postText else { return "" }
        return text.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression, range: nil)
    }
    
    var formattedTime: String {
        guard let timeInt = Double(time) else { return "" }
        let date = Date(timeIntervalSince1970: timeInt)
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }

    enum CodingKeys: String, CodingKey {
        case id, postText, publisher, postFile, postFileThumb, postPhoto, time, videoViews, reaction
        case postID = "post_id"
        case isLiked = "is_liked"
    }
}

struct Reaction: Codable {
    let isReacted: Bool?
    let type: String?
    let count: Int?

    enum CodingKeys: String, CodingKey {
        case isReacted = "is_reacted"
        case type, count
    }
}

struct Publisher: Codable {
    let username: String
    let firstName: String?
    let lastName: String?
    let avatar: String
    let isVerified: Int
    let pageName: String?
    let pageTitle: String?
    
    var fullName: String {
        if let pageTitle = pageTitle, !pageTitle.isEmpty {
            return pageTitle
        } else if let pageName = pageName, !pageName.isEmpty {
            return pageName
        } else if let firstName = firstName, let lastName = lastName, !firstName.isEmpty, !lastName.isEmpty {
            return "\(firstName) \(lastName)"
        } else if let firstName = firstName, !firstName.isEmpty {
            return firstName
        } else if let lastName = lastName, !lastName.isEmpty {
            return lastName
        }
        return "Guest User"
    }

    enum CodingKeys: String, CodingKey {
        case username, avatar
        case firstName = "first_name"
        case lastName = "last_name"
        case isVerified = "is_verified"
        case pageName = "page_name"
        case pageTitle = "page_title"
    }
}


struct CommentAPIResponse: Codable {
    let apiStatus: Int
    let data: CommentResponse

    enum CodingKeys: String, CodingKey {
        case apiStatus = "api_status"
        case data
    }
}

struct CommentResponse: Codable {
    let id: String
    let user_id: String
    let page_id: String
    let post_id: String
    let text: String
    let time: String
    let publisher: Publisher // Re-using the existing Publisher struct

    // You might need to add more fields if the response contains other data you want to use
}

enum APIError: Error, LocalizedError {
    case noAccessToken
    case invalidURL
    case noData
    case apiError(statusCode: Int)

    var errorDescription: String? {
        switch self {
        case .noAccessToken:
            return "Access token is missing. Please log in."
        case .invalidURL:
            return "Invalid URL for the API request."
        case .noData:
            return "No data received from the API."
        case .apiError(let statusCode):
            return "API returned an error with status code: \(statusCode)."
        }
    }
}
