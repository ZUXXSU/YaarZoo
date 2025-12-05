import Foundation
import Combine

class RegistrationViewModel: ObservableObject {
    @Published var username = ""
    @Published var email = ""
    @Published var password = ""
    @Published var confirmPassword = ""
    @Published var gender = "Select gender"
    @Published var agreesToTerms = false
    
    @Published var errorMessage: String? = nil
    @Published var isLoading = false
    
    let genders = ["Select gender", "Male", "Female", "Other"]
    
    func register() {
        guard validateInputs() else {
            return
        }
        
        // Perform registration logic here
    }
    
    private func validateInputs() -> Bool {
        if username.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty {
            errorMessage = "All fields are required"
            return false
        }
        
        if password != confirmPassword {
            errorMessage = "Passwords do not match"
            return false
        }
        
        if gender == "Select gender" {
            errorMessage = "Please select a gender"
            return false
        }
        
        if !agreesToTerms {
            errorMessage = "You must agree to the terms and conditions"
            return false
        }
        
        return true
    }
}
