import SwiftUI
import Combine

struct LoginView: View {
    @StateObject private var viewModel = LoginViewModel()
    @Environment(AppState.self) private var appState

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                VStack(spacing: 0) {
                    
                    VStack(alignment: .leading, spacing: 5) {
                        // Logo
                        Image("logo")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 25)
                            .padding(.bottom, 20)
                        
                        Text("Connect")
                            .font(.system(size: 35, weight: .bold))
                            .foregroundStyle(Color(red: 0.85, green: 0.3, blue: 0.3))
                        
                        Text("With Friends")
                            .font(.system(size: 35, weight: .bold))
                            .foregroundStyle(Color(red: 0.2, green: 0.2, blue: 0.2))
                        
                        Text("Share What's New And **Life Moments**\nWith **Your Friends**")
                            .font(.body)
                            .fixedSize(horizontal: false, vertical: true)
                            .foregroundStyle(.gray)
                            .padding(.top, 10)
                            .lineSpacing(4)
                        
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 60)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Spacer()
                    
                    VStack(spacing: 20) {
                        
                        HStack {
                            Text("Welcome Back!")
                                .font(.title2)
                                .bold()
                            Text("👋")
                                .font(.title2)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                        // Dynamic Error Banner
                        if let error = viewModel.errorMessage {
                            HStack {
                                Image(systemName: "exclamationmark.circle.fill")
                                Text(error)
                                    .font(.subheadline)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .foregroundStyle(.white)
                            .background(Color(red: 0.95, green: 0.5, blue: 0.5), in: RoundedRectangle(cornerRadius: 12))
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }
                        
                        // Inputs
                        VStack(alignment: .leading, spacing: 16) {
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Enter Your Username")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                TextField("", text: $viewModel.username)
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                    )
                                    .textInputAutocapitalization(.never)
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Enter Your Password")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                SecureField("", text: $viewModel.password)
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                    )
                            }
                        }
                        
                        // Remember Me row
                        HStack {
                            Button(action: { viewModel.rememberMe.toggle() }) {
                                HStack(spacing: 8) {
                                    Image(systemName: viewModel.rememberMe ? "checkmark.square.fill" : "square")
                                        .foregroundStyle(.black)
                                    Text("Remember this device")
                                        .foregroundStyle(.black)
                                        .font(.subheadline)
                                }
                            }
                            Spacer()
                            Button("Forgot Password?") { }
                                .font(.subheadline)
                                .foregroundStyle(Color(red: 0.85, green: 0.3, blue: 0.3))
                        }
                        
                            Button {
                                viewModel.performLogin()
                            } label: {
                                Text("Sign In")
                                    .fontWeight(.bold)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color(red: 0.75, green: 0.25, blue: 0.3))
                                    .foregroundStyle(.white)
                                    .cornerRadius(12)
                            }
                        
                        
                        HStack(spacing: 4) {
                            Text("If you don't have an account, you can")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                            Button("Register here!") {
                                viewModel.isShowingRegistration = true
                            }
                            .font(.footnote)
                            .bold()
                            .foregroundStyle(Color(red: 0.85, green: 0.3, blue: 0.3))
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                        
                        // Avatars footer
                        HStack(spacing: -10) {
                            ForEach(0..<5, id: \.self) { _ in
                                Circle()
                                    .fill(Color.gray.opacity(0.3))
                                    .frame(width: 35, height: 35)
                                    .overlay(Circle().stroke(.white, lineWidth: 2))
                                    .overlay(Text("👤").font(.caption2))
                            }
                        }
                        .padding(.top, 10)
                        
                    }
                    .padding(24)
                    .background(Color.white)
                    .clipShape(TopRoundedRectangle(radius: 30))
                    .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: -5)
                }
            }
        }
        .edgesIgnoringSafeArea(.bottom)
        .sheet(isPresented: $viewModel.isShowingRegistration) {
            RegistrationView()
        }
        .onReceive(viewModel.$isLoggedIn) { isLoggedIn in
            if isLoggedIn {
                appState.isLoggedIn = true
            }
        }
    }
}

// Keep the shape helper local to this file
struct TopRoundedRectangle: Shape {
    var radius: CGFloat
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + radius))
        path.addArc(center: CGPoint(x: rect.minX + radius, y: rect.minY + radius), radius: radius, startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
        path.addLine(to: CGPoint(x: rect.maxX - radius, y: rect.minY))
        path.addArc(center: CGPoint(x: rect.maxX - radius, y: rect.minY + radius), radius: radius, startAngle: .degrees(270), endAngle: .degrees(0), clockwise: false)
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

#Preview {
    LoginView()
        .environment(AppState())
}
