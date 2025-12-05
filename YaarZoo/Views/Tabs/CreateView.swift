import SwiftUI

struct CreateView: View {
    @StateObject private var viewModel = CreateViewModel()
    
    var body: some View {
        VStack(spacing: 20) {
            // Top bar with user image and input field
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "person.circle.fill") // Replace with your user image
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40, height: 40)
                    .foregroundColor(.gray)

                VStack(alignment: .leading) {
                    TextField("What's going on? #Hashtag.. @Mention.. Link..", text: $viewModel.postText)
                        .font(.system(size: 14))
                        .padding(10)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(10)
                    
                    HStack {
                        Spacer()
                        Image(systemName: "face.smiling") // Emoji icon
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding(.horizontal)

            // Action buttons grid
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                ActionButton(icon: "photo", text: "upload images")
                ActionButton(icon: "list.bullet.rectangle", text: "create poll")
                ActionButton(icon: "video", text: "upload video")
                ActionButton(icon: "gif", text: "gif") // You might need a custom icon for gif
                ActionButton(icon: "mic", text: "record voice")
                ActionButton(icon: "heart", text: "feelings")
                ActionButton(icon: "cloud.upload", text: "upload files")
                ActionButton(icon: "cart", text: "sell product")
                ActionButton(icon: "mappin.and.ellipse", text: "location")
                ActionButton(icon: "music.note", text: "audio upload")
                ActionButton(icon: "film", text: "upload reels")
            }
            .padding(.horizontal)

            Spacer()

            // Bottom bar with privacy, count, live and share buttons
            HStack {
                HStack {
                    Image(systemName: "globe")
                    Text("Everyone")
                }
                .padding(10)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(20)

                Text("4990")
                    .font(.caption)
                    .foregroundColor(.gray)

                Spacer()

                HStack {
                    Image(systemName: "play.circle.fill")
                    Text("Live")
                }
                .padding(10)
                .background(Color.red.opacity(0.1))
                .cornerRadius(20)
                .foregroundColor(.red)

                Button(action: {
                    viewModel.sharePost()
                }) {
                    Text("Share")
                        .fontWeight(.bold)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 20)
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(20)
                }
            }
            .padding()
        }
    }
}

// Custom view for action buttons
struct ActionButton: View {
    var icon: String
    var text: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.red)
            Text(text)
                .font(.system(size: 14))
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .cornerRadius(10)
        .shadow(color: Color.gray.opacity(0.2), radius: 5, x: 0, y: 2)
    }
}

#Preview {
    CreateView()
}
