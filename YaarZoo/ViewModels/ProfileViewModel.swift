import Foundation
import Combine

class ProfileViewModel: ObservableObject {
    @Published var tabs: [TabItem] = [
        TabItem(icon: "clock", title: "Timeline", isSelected: true),
        TabItem(icon: "person.3", title: "Groups"),
        TabItem(icon: "heart", title: "Likes"),
        TabItem(icon: "person.2", title: "Friends"),
        TabItem(icon: "photo", title: "Photos"),
        TabItem(icon: "play.rectangle", title: "Videos"),
        TabItem(icon: "film", title: "Reels")
    ]
    
    @Published var completionTasks: [CompletionTask] = [
        CompletionTask(icon: "person.crop.circle.badge.plus", title: "Add your profile picture"),
        CompletionTask(icon: "pencil", title: "Add your name"),
        CompletionTask(icon: "briefcase", title: "Add your workplace"),
        CompletionTask(icon: "globe", title: "Add your country"),
        CompletionTask(icon: "mappin.and.ellipse", title: "Add your address")
    ]
    
    @Published var postText: String = ""
    
    func createPost() {
        // Perform create post logic here
    }
}
