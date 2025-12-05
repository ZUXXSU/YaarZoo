import SwiftUI

struct MainContainerView: View {
    @Environment(AppState.self) private var appState
    @State private var isDrawerOpen: Bool = false
    @State private var mainViewSelection: Int = 0
    @State private var selectedTab: Int = 0

    var body: some View {
        ZStack(alignment: .leading) {
            // Drawer background overlay
            if isDrawerOpen {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                    .onTapGesture { withAnimation(.easeInOut) { isDrawerOpen = false } }
            }

            // Main content with app bar and tabs
            NavigationStack {
                content
                    .navigationTitle(titleForTab(mainViewSelection: mainViewSelection, selectedTab: selectedTab))
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button {
                                withAnimation(.easeInOut) { isDrawerOpen.toggle() }
                            } label: {
                                Image(systemName: "line.3.horizontal")
                            }
                            .accessibilityLabel("Open menu")
                        }
                        ToolbarItemGroup(placement: .topBarTrailing) {
                            Button {
                                // Dummy search action
                            } label: {
                                Image(systemName: "magnifyingglass")
                            }
                            Button {
                                // Since the user is logged in to see this view,
                                // this button just takes them to their profile.
                                mainViewSelection = 6
                            } label: {
                                Image(systemName: "person.circle")
                            }
                        }
                    }
            }
            .disabled(isDrawerOpen)

            // Left drawer
            DrawerView(isOpen: $isDrawerOpen, selectedTab: $mainViewSelection)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch mainViewSelection {
        case 0:
            MainTabView(selectedTab: $selectedTab)
        case 1:
            UsersView()
        case 2:
            PagesView()
        case 3:
            GroupsView()
        case 4:
            BlogView()
        case 5:
            MarketView()
        case 6:
            ProfileView()
        default:
            MainTabView(selectedTab: $selectedTab)
        }
    }

    private func titleForTab(mainViewSelection: Int, selectedTab: Int) -> String {
        if mainViewSelection == 0 {
            switch selectedTab {
            case 0: return "Posts"
            case 1: return "Discover"
            case 2: return "Create"
            case 3: return "Inbox"
            default: return "YaarZoo"
            }
        } else {
            switch mainViewSelection {
            case 1: return "Users"
            case 2: return "Pages"
            case 3: return "Groups"
            case 4: return "Blog"
            case 5: return "Market"
            case 6: return "Profile"
            default: return "YaarZoo"
            }
        }
    }
}

struct DrawerView: View {
    // Assuming AppState is an Observable class
    @Environment(AppState.self) private var appState
    @Binding var isOpen: Bool
    @Binding var selectedTab: Int

    private let width: CGFloat = 280

    var body: some View {
        ZStack(alignment: .leading) {
            // 1. Background Overlay (Dimming effect + Tap to close)
            if isOpen {
                Color.black
                    .opacity(0.3)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeInOut) {
                            isOpen = false
                        }
                    }
                    .transition(.opacity)
            }

            // 2. Drawer Content
            HStack(spacing: 0) {
                VStack(spacing: 0) {
                    
                    // --- HEADER SECTION START ---
                    ZStack(alignment: .center) {
                        // Optional: Header Background Color (White matches the left side of your logo)
                        Color.white
                        
                        // LOGO IMAGE FIX
                        Image("logo") // Ensure this name matches your Assets exactly
                            .resizable()
                            .scaledToFit() // CHANGED: fit ensures the wide logo isn't clipped
                            .frame(maxWidth: width - 40) // Leave some breathing room on sides
                            .padding(.top, 50) // CHANGED: Push down to avoid Status Bar/Notch
                            .padding(.bottom, 20)
                    }
                    .frame(width: width, height: 160) // Fixed header height
                    // --- HEADER SECTION END ---

                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 15) {
                            Group {
                                DrawerButton(title: "Posts", icon: "doc.text.image", index: 0, selection: $selectedTab, action: closeDrawer)
                                DrawerButton(title: "Users", icon: "person.2", index: 1, selection: $selectedTab, action: closeDrawer)
                                DrawerButton(title: "Pages", icon: "newspaper", index: 2, selection: $selectedTab, action: closeDrawer)
                                DrawerButton(title: "Groups", icon: "person.3", index: 3, selection: $selectedTab, action: closeDrawer)
                                DrawerButton(title: "Blog", icon: "text.bubble", index: 4, selection: $selectedTab, action: closeDrawer)
                                DrawerButton(title: "Market", icon: "cart", index: 5, selection: $selectedTab, action: closeDrawer)
                                DrawerButton(title: "Profile", icon: "person", index: 6, selection: $selectedTab, action: closeDrawer)
                            }

                            if appState.isLoggedIn {
                                Divider().padding(.vertical)
                                Button(action: {
                                    appState.logout()
                                    closeDrawer()
                                }) {
                                    HStack {
                                        Image(systemName: "arrow.left.square")
                                            .font(.title3)
                                            .frame(width: 30)
                                        Text("Logout")
                                            .font(.headline)
                                    }
                                    .foregroundColor(.red)
                                }
                            }
                        }
                        .padding(.top, 20)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 50)
                    }

                    Spacer()
                }
                .frame(width: width)
                .background(.ultraThickMaterial)
                .ignoresSafeArea() // Keeps the drawer extending to the top/bottom edges

                Spacer()
            }
            .offset(x: isOpen ? 0 : -width)
            .animation(.easeInOut(duration: 0.3), value: isOpen)
        }
    }

    private func closeDrawer() {
        withAnimation(.easeInOut) {
            isOpen = false
        }
    }
}



                        



                        // 3. Helper View to clean up the Main View



                        struct DrawerButton: View {



                            let title: String



                            let icon: String



                            let index: Int



                            @Binding var selection: Int



                            let action: () -> Void



                            



                            var body: some View {



                                Button {



                                    selection = index



                                    action()



                                } label: {



                                    HStack {



                                        Image(systemName: icon)



                                            .font(.title3)



                                            .frame(width: 30) // Fixed width for alignment



                                        Text(title)



                                            .font(.headline)



                                    }



                                    .foregroundColor(selection == index ? .blue : .primary) // Highlight selected



                                    .frame(maxWidth: .infinity, alignment: .leading)



                                    .padding(.vertical, 8)



                                }



                            }



                        }



                        



                        // Preview to test it



                        struct DrawerPreview: View {



                            @State var open = true



                            @State var tab = 0



                            



                            var body: some View {



                                ZStack {



                                    Color.cyan.ignoresSafeArea() // Main content background



                                    Text("Main Content")



                                    



                                    DrawerView(isOpen: $open, selectedTab: $tab)



                                }



                            }



                        }



                        



                        struct MainTabView: View {

                            @Binding var selectedTab: Int

                            var body: some View {

                                TabView(selection: $selectedTab) {

                                    PostsView()

                                        .tabItem { Label("Posts", systemImage: "house") }

                                        .tag(0)

                                    

                                    DiscoverView()

                                        .tabItem { Label("Discover", systemImage: "safari") }

                                        .tag(1)



                                    CreateView()

                                        .tabItem { Label("Create", systemImage: "plus.square.on.square") }

                                        .tag(2)



                                                                        InboxView()



                                                                            .tabItem { Label("Inbox", systemImage: "tray") }



                                                                            .tag(3)



                                                                    }



                                                                }



                                                            }

#Preview {
    MainContainerView()
        .environment(AppState())
}
