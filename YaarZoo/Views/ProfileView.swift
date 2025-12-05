import SwiftUI

// MARK: - Models and Helpers

// Model for a tab item
struct TabItem: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    var isSelected: Bool = false
}

// Model for a profile completion task
struct CompletionTask: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
}

// MARK: - Main ProfileView

struct ProfileView: View {
    @StateObject private var viewModel = ProfileViewModel()
    
    // MARK: - Properties
    // Brand color from the logo
    let brandRed = Color(red: 238/255, green: 65/255, blue: 85/255)
    // Light gray background color
    let lightGray = Color(red: 245/255, green: 245/255, blue: 245/255)
    
    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // MARK: 1. Header Section (Banner and User Info)
                headerSection
                
                // MARK: 2. Tab Bar Section (Timeline, Groups, etc.)
                tabBarSection
                    .padding(.vertical)
                    .background(Color.white)

                VStack(spacing: 20) {
                    // MARK: 3. Profile Completion Section
                    profileCompletionSection
                    
                    // MARK: 4. Create Post Section
                    createPostSection
                    
                    // MARK: 5. Post Feed Section (Placeholder)
                    postFeedSection
                    
                    // MARK: 6. Sidebar Elements (Online status, lists, etc.)
                    // Moved to bottom for mobile layout
                    sidebarElementsSection
                }
                .padding()
                .background(lightGray)
            }
        }
        .edgesIgnoringSafeArea(.top) // Extend banner behind status bar
        .background(lightGray)
    }
    
    // MARK: - Section Views
    
    // View for the top header with banner and user details
    var headerSection: some View {
        ZStack(alignment: .bottomLeading) {
            // Banner Image (Using a gradient and symbol as a placeholder)
            // Replace with your actual banner image
            Rectangle()
                .fill(LinearGradient(gradient: Gradient(colors: [Color.purple.opacity(0.5), Color.blue.opacity(0.5)]), startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(
                    Image(systemName: "sparkles")
                        .resizable()
                        .scaledToFill()
                        .opacity(0.3)
                )
                .frame(height: 250)
            
            // Overlay Content
            VStack(alignment: .leading) {
                Spacer().frame(height:100)
                HStack(alignment: .bottom, spacing: 15) {                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .foregroundColor(.gray)
                        .background(Color.white)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.white, lineWidth: 3))

                    VStack(alignment: .leading, spacing: 5) {
                        Text("testuser")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        Text("@testuser")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    Spacer()
                    
                    // Action Buttons (Edit, Activities)
                    VStack(spacing: 10) {
                        Button(action: {}) {
                            Label("Edit", systemImage: "pencil")
                                .font(.caption)
                                .padding(.vertical, 8)
                                .padding(.horizontal, 12)
                                .background(Color.white)
                                .foregroundColor(brandRed)
                                .cornerRadius(20)
                        }
                        
                        Button(action: {}) {
                            Label("Activities", systemImage: "clock")
                                .font(.caption)
                                .padding(.vertical, 8)
                                .padding(.horizontal, 12)
                                .background(Color.white)
                                .foregroundColor(brandRed)
                                .cornerRadius(20)
                        }
                    }
                }
                .padding(.all)
            }
        }
    }
    
    // View for the horizontal tab bar
    var tabBarSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 20) {
                ForEach(viewModel.tabs) { tab in
                    TabItemView(icon: tab.icon, title: tab.title, isSelected: tab.isSelected, brandColor: brandRed)
                }
            }
            .padding(.horizontal)
        }
    }
    
    // View for the profile completion progress and tasks
    var profileCompletionSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Profile Completion")
                .font(.headline)
            
            HStack(spacing: 20) {
                // Progress Circle
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.2), lineWidth: 5)
                        .frame(width: 60, height: 60)
                    Circle()
                        .trim(from: 0.0, to: 0.0) // 0% completion
                        .stroke(brandRed, lineWidth: 5)
                        .frame(width: 60, height: 60)
                        .rotationEffect(Angle(degrees: -90))
                    Text("0%")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(brandRed)
                }
                
                // Horizontal list of tasks
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(viewModel.completionTasks) { task in
                            Button(action: {}) {
                                Label(task.title, systemImage: task.icon)
                                    .font(.caption)
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 12)
                                    .background(Color.white)
                                    .foregroundColor(.black)
                                    .cornerRadius(20)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                    )
                            }
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(10)
    }
    
    // View for creating a new post
        var createPostSection: some View {
            VStack(spacing: 15) {
                // 1. Input Row
                HStack(spacing: 10) {
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .frame(width: 40, height: 40)
                        .foregroundColor(.gray)
                    
                    TextField("What's going on? #Hashtag.. @Mention..", text: $viewModel.postText)
                        .font(.system(size: 14)) // Adjusted font size for better fit
                        .padding(10)
                        .background(lightGray)
                        .cornerRadius(20)
                    
                    Button(action: {
                        viewModel.createPost()
                    }) {
                        Text("Post") // Shortened text to fit mobile screens better
                            .font(.caption)
                            .fontWeight(.bold)
                            .padding(.vertical, 10)
                            .padding(.horizontal, 15)
                            .background(brandRed)
                            .foregroundColor(.white)
                            .cornerRadius(20)
                    }
                }
                
                // 2. Action Buttons Row (Corrected)
                // Fix: Removed 'mainAxisAlignment' and used Spacers/Frames
                HStack(spacing: 0) {
                    QuickActionButton(icon: "photo", title: "Images", color: brandRed)
                    Spacer()
                    QuickActionButton(icon: "list.bullet.rectangle", title: "Poll", color: brandRed)
                    Spacer()
                    QuickActionButton(icon: "play.rectangle", title: "Video", color: brandRed)
                    Spacer()
                    QuickActionButton(icon: "ellipsis.circle", title: "More", color: brandRed)
                }
            }
            .padding()
            .background(Color.white)
            .cornerRadius(10)
        }
    
    // Placeholder view for the user's posts
    var postFeedSection: some View {
        VStack(spacing: 20) {
            VStack {
                Image(systemName: "person.fill.questionmark")
                    .font(.system(size: 50))
                    .foregroundColor(.gray)
                Text("testuser has not posted anything yet")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity)
            .padding(50)
            .background(Color.white)
            .cornerRadius(10)
        }
    }
    
    // View for elements that were in the sidebar in the original image
    var sidebarElementsSection: some View {
        VStack(spacing: 10) {
            // Online Status & Post Count
            HStack {
                HStack {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 10, height: 10)
                    Text("Online")
                        .font(.caption)
                }
                Spacer()
                HStack {
                    Image(systemName: "person.fill")
                    Text("Male")
                        .font(.caption)
                }
                Spacer()
                HStack {
                    Image(systemName: "clock")
                    Text("posts")
                        .font(.caption)
                    Text("0")
                        .font(.caption)
                        .padding(5)
                        .background(brandRed)
                        .foregroundColor(.white)
                        .clipShape(Circle())
                }
            }
            .padding()
            .background(Color.white)
            .cornerRadius(10)
            
            // Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                TextField("Search for posts", text: .constant(""))
            }
            .padding(10)
            .background(Color.white)
            .cornerRadius(20)

            // Expandable Lists
            ExpandableListItem(title: "Albums (0)")
            ExpandableListItem(title: "Friends (0)")
            ExpandableListItem(title: "Likes (0)")
            ExpandableListItem(title: "Groups (0)")
            
            // Footer
            HStack {
                Text("© 2025 yaarzoo.com")
                Spacer()
                Text("Language")
            }
            .font(.caption)
            .foregroundColor(.gray)
            .padding(.top)
        }
    }
}

// MARK: - Helper Views

// View for a single item in the tab bar
struct TabItemView: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let brandColor: Color
    
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
            Text(title)
        }
        .font(.subheadline)
        .foregroundColor(isSelected ? brandColor : .gray)
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(isSelected ? brandColor.opacity(0.1) : Color.clear)
        .cornerRadius(20)
    }
}

struct QuickActionButton: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        Button(action: {}) {
            VStack(spacing: 5) { // Changed to VStack for vertical stacking (Icon above Text) if space is tight, or keep HStack
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(color)
                Text(title)
                    .font(.caption2) // Smaller font
                    .foregroundColor(.black)
                    .fixedSize(horizontal: true, vertical: false) // Prevents text truncation
            }
        }
    }
}

// View for the expandable lists (Albums, Friends, etc.)
struct ExpandableListItem: View {
    let title: String
    @State private var isExpanded = false
    
    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            // Content would go here
            Text("No items")
                .font(.caption)
                .foregroundColor(.gray)
                .padding()
        } label: {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(10)
    }
}

// MARK: - Preview

#Preview {
    ProfileView()
}
