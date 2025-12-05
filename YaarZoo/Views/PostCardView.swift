import SwiftUI
import AVKit

struct PostCardView: View {
    @StateObject var viewModel: PostCardViewModel
    @State private var player: AVPlayer?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            
            HStack(alignment: .top) {
                AsyncImage(url: URL(string: viewModel.post.publisher.avatar)) { phase in
                    if let image = phase.image {
                        image.resizable().aspectRatio(contentMode: .fill)
                    } else {
                        Color.gray.opacity(0.3)
                    }
                }
                .frame(width: 45, height: 45)
                .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 4) {
                        Text(viewModel.post.publisher.fullName)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        if viewModel.post.publisher.isVerified == 1 {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundColor(.blue)
                                .font(.system(size: 12))
                        }
                        
                        Text("Ultima Member")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(LinearGradient(colors: [.orange, .yellow], startPoint: .leading, endPoint: .trailing)))
                    }
                    
                    Text(viewModel.post.formattedTime)
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Image(systemName: "chevron.down")
                    .foregroundColor(.gray)
            }
            .padding(.all)
            
            if !viewModel.post.cleanText.isEmpty {
                Text(viewModel.post.cleanText)
                    .font(.body)
                    .foregroundColor(.primary)
                    .padding(.horizontal)
            }
            
            if let videoUrlString = viewModel.post.postFile, !videoUrlString.isEmpty, let url = URL(string: videoUrlString) {
                ZStack {
                    VideoPlayer(player: player)
                        .frame(height: 250)
                        .onAppear {
                            self.player = AVPlayer(url: url)
                        }
                        .onDisappear {
                            self.player?.pause()
                            self.player = nil
                        }
                }
                .background(Color.black)
            }
            else if let photoUrlString = viewModel.post.postPhoto, !photoUrlString.isEmpty, let url = URL(string: photoUrlString) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(maxWidth: .infinity)
                            .clipped()
                    case .failure:
                        Rectangle().fill(Color.gray.opacity(0.3)).frame(height: 200)
                    case .empty:
                        ProgressView().frame(height: 200).frame(maxWidth: .infinity)
                    @unknown default:
                        EmptyView()
                    }
                }
                .onDisappear {
                    URLCache.shared.removeCachedResponse(for: URLRequest(url: url))
                }
            }
            
            HStack(spacing: 20) {
                Button(action: {
                    viewModel.likePost(postID: viewModel.post.postID) { _ in }
                }) {
                    Label("Like", systemImage: viewModel.isLiked ? "hand.thumbsup.fill" : "hand.thumbsup")
                        .foregroundColor(viewModel.isLiked ? .blue : .gray)
                }
                Button(action: {}) {
                    Label("Comment", systemImage: "bubble.left")
                }
                Button(action: {}) {
                    Label("Share", systemImage: "arrowshape.turn.up.right")
                }
                Spacer()
                if let views = viewModel.post.videoViews {
                    Text("\(views) views")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
                }
            }
            .font(.system(size: 14, weight: .medium))
            .foregroundColor(.gray)
            .padding(.horizontal)
            .padding(.top, 4)
            
            HStack {
                AsyncImage(url: URL(string: viewModel.post.publisher.avatar)) { phase in
                    if let image = phase.image {
                        image.resizable()
                    }
                    else {
                        Color.gray
                    }
                }
                .frame(width: 30, height: 30)
                .clipShape(Circle())
                
                // Replaced Text with TextField
                TextField("Write a comment...", text: $viewModel.commentText)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(UIColor.secondarySystemBackground))
                    .cornerRadius(8)
                
                Button(action: {
                    viewModel.postComment()
                }) {
                    Image(systemName: "paperplane.fill")
                        .foregroundColor(.blue)
                        .font(.system(size: 20))
                }
                .disabled(viewModel.commentText.isEmpty) // Disable send button if text is empty
            }
            .padding(.horizontal)
            .padding(.bottom, 12)
            
        }
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
        .padding(.horizontal, 8)
    }
}
