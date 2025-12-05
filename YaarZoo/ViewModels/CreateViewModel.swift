import Foundation
import Combine

class CreateViewModel: ObservableObject {
    @Published var postText: String = ""
    
    func sharePost() {
    }
}
