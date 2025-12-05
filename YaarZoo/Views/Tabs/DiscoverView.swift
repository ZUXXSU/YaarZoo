import SwiftUI

struct DiscoverView: View {
    @StateObject var viewModel = DiscoverViewModel()
    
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
        .navigationTitle("Discover")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.fetchPosts()
        }
    }
}

#Preview {
    DiscoverView()
}
