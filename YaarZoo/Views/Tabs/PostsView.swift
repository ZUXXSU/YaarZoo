import SwiftUI

struct PostsView: View {
    @StateObject var viewModel = PostsViewModel()
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                if viewModel.isLoading {
                    ProgressView()
                        .padding(.top, 50)
                } else {
                    ForEach(viewModel.posts) { post in
                        PostCardView(viewModel: PostCardViewModel(post: post))
                    }
                }
            }
            .padding(.vertical)
        }
        .background(Color(UIColor.systemGroupedBackground))
        .navigationTitle("News Feed")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.fetchPosts()
        }
    }
}

#Preview {
    PostsView()
}
