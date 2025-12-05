import SwiftUI

struct RegistrationView: View {
    @StateObject private var viewModel = RegistrationViewModel()

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                VStack(spacing: 0) {
                    
                    VStack(alignment: .leading, spacing: 5) {
                        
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
                        
                        
                        
                        // Inputs
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Regiser 🚀")
                                .font(.system(size: 35, weight: .bold))
                                .foregroundStyle(Color(red: 0.2, green: 0.2, blue: 0.2))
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
                            TextField("Username", text: $viewModel.username).modifier(FormInput())
                            TextField("E-mail", text: $viewModel.email).modifier(FormInput())
                            SecureField("Password", text: $viewModel.password).modifier(FormInput())
                            SecureField("Confirm Password", text: $viewModel.confirmPassword).modifier(FormInput())
                            
                            Picker("Gender", selection: $viewModel.gender) {
                                ForEach(viewModel.genders, id: \.self) {
                                    Text($0)
                                }
                            }
                            .pickerStyle(MenuPickerStyle())
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.gray.opacity(0.3), lineWidth: 1))
                        }
                        
                        Toggle(isOn: $viewModel.agreesToTerms) {
                            Text("By creating your account, you agree to our Terms of Use & Privacy Policy")
                                .font(.footnote)
                                
                        }
                        .toggleStyle(CheckboxToggleStyle())

                        Button {
                            viewModel.register()
                        } label: {
                            Text("Sign Up")
                                .fontWeight(.bold)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(red: 0.75, green: 0.25, blue: 0.3))
                                .foregroundStyle(.white)
                                .cornerRadius(12)
                        }
                    }
                    .padding(24)
                    .background(Color.white)
                    .clipShape(TopRoundedRectangle(radius: 30))
                    .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: -5)
                }
            }
        }
        .edgesIgnoringSafeArea(.bottom)
    }
}

// Custom modifier for text fields
struct FormInput: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background(Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
            )
            .textInputAutocapitalization(.never)
    }
}

// Custom ToggleStyle for checkbox
struct CheckboxToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button(action: {
            configuration.isOn.toggle()
        }) {
            HStack(spacing: 8) {
                Image(systemName: configuration.isOn ? "checkmark.square.fill" : "square")
                    .foregroundStyle(.black)
                configuration.label
            }
        }
    }
}

#Preview {
    RegistrationView()
}
