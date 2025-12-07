import SwiftUI

struct RegisterScreen: View {
    @EnvironmentObject var navigationManager: NavigationManager
    @EnvironmentObject var authManager: AuthManager
    @FocusState private var focusedField: Field?
    
    let gradient = LinearGradient(
        colors: [Color.orange, Color.yellow],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    enum Field: Hashable {
        case userName, email, password, confirmPassword
    }
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 40) {
                    Spacer(minLength: 60)

                    headerView
                    
                    inputFields
                    
                    registerButton
                    
                    divider
                    
                    signInPrompt
                    
                    Spacer()
                }
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)

        .alert("Error", isPresented: Binding(
            get: { authManager.alertMessage != nil },
            set: { if !$0 { authManager.alertMessage = nil } }
        )) {
            Button("OK") { authManager.alertMessage = nil }
        } message: {
            if let message = authManager.alertMessage {
                Text(message)
            }
        }
    }
    
        // MARK: - Header
    private var headerView: some View {
        VStack(alignment: .center, spacing: 12) {
            Image(systemName: "person.fill.badge.plus")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .foregroundStyle(gradient)
            
            VStack(alignment: .center, spacing: 4){
                Text("Create Account")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(gradient)
                
                Text("Sign up to get started")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
        }
    }
    
        // MARK: - Input Fields
    private var inputFields: some View {
        VStack(spacing: 16) {
            CustomTextField(
                icon: "person.fill",
                placeholder: "Username",
                text: $authManager.userName
            )
            .textContentType(.username)
            .autocapitalization(.none)
            .autocorrectionDisabled()
            .focused($focusedField, equals: .userName)
            .submitLabel(.next)
            .onSubmit { focusedField = .email }
            
            CustomTextField(
                icon: "envelope.fill",
                placeholder: "Email",
                text: $authManager.email
            )
            .textContentType(.emailAddress)
            .keyboardType(.emailAddress)
            .autocapitalization(.none)
            .autocorrectionDisabled()
            .focused($focusedField, equals: .email)
            .submitLabel(.next)
            .onSubmit { focusedField = .password }
            
            CustomSecureField(
                icon: "lock.fill",
                placeholder: "Password",
                text: $authManager.password
            )
            .textContentType(.newPassword)
            .focused($focusedField, equals: .password)
            .submitLabel(.next)
            .onSubmit { focusedField = .confirmPassword }
            
            CustomSecureField(
                icon: "lock.fill",
                placeholder: "Confirm Password",
                text: $authManager.confirmPassword
            )
            .textContentType(.newPassword)
            .focused($focusedField, equals: .confirmPassword)
            .submitLabel(.done)
            .onSubmit { authManager.signUp() }
            
            passwordRequirements
        }
        .padding(.horizontal, 24)
    }
    
        // MARK: - Password Requirements
    private var passwordRequirements: some View {
        VStack(alignment: .leading, spacing: 8) {
            RequirementRow(
                text: "At least 6 characters",
                isMet: authManager.password.count >= 6
            )
            RequirementRow(
                text: "Passwords match",
                isMet: !authManager.password.isEmpty
                && !authManager.confirmPassword.isEmpty
                && authManager.password == authManager.confirmPassword
            )
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
    }
    
        // MARK: - Divider
    private var divider: some View {
        HStack(spacing: 16) {
            Rectangle()
                .fill(Color.gray.opacity(0.3))
                .frame(height: 1)
            
            Text("OR")
                .font(.caption)
                .foregroundColor(.gray)
            
            Rectangle()
                .fill(Color.gray.opacity(0.3))
                .frame(height: 1)
        }
        .padding(.horizontal, 40)
    }
    
        // MARK: - Sign In Prompt
    private var signInPrompt: some View {
        HStack(spacing: 4) {
            Text("Already Have An Account?")
                .foregroundColor(.gray)
            
            Button(action: {
                navigationManager.navigateTo(.login)
            }) {
                Text("Sign In")
                    .fontWeight(.semibold)
                    .foregroundStyle(gradient)
            }
        }
        .font(.subheadline)
    }
    
        // MARK: - Register Button
    private var registerButton: some View {
        Button(action: {
            focusedField = nil
            authManager.signUp()
        }) {
            Group {
                if authManager.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text("Create Account")
                        .font(.headline)
                        .fontWeight(.bold)
                }
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 55)
            .background(gradient)
            .cornerRadius(12)
            .shadow(color: .orange.opacity(0.3), radius: 8, x: 0, y: 4)
        }
        .disabled(authManager.isLoading || !isFormValid)
        .opacity(isFormValid ? 1.0 : 0.6)
        .padding(.horizontal, 24)
        .padding(.top, 10)
    }
    
        // MARK: - Form Validation
    private var isFormValid: Bool {
        !authManager.userName.isEmpty &&
        !authManager.email.isEmpty &&
        authManager.password.count >= 6 &&
        authManager.password == authManager.confirmPassword
    }
}

    // MARK: - Custom Text Field
struct CustomTextField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.gray)
                .frame(width: 20)
            
            TextField(placeholder, text: $text)
                .foregroundColor(.black)
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
}

    // MARK: - Custom Secure Field
struct CustomSecureField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String
    @State private var isSecured = true
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.gray)
                .frame(width: 20)
            
            if isSecured {
                SecureField(placeholder, text: $text)
                    .foregroundColor(.black)
            } else {
                TextField(placeholder, text: $text)
                    .foregroundColor(.black)
            }
            
            Button(action: { isSecured.toggle() }) {
                Image(systemName: isSecured ? "eye.slash.fill" : "eye.fill")
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
}

    // MARK: - Requirement Row
struct RequirementRow: View {
    let text: String
    let isMet: Bool
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: isMet ? "checkmark.circle.fill" : "circle")
                .foregroundColor(isMet ? .green : .gray)
                .font(.caption)
            
            Text(text)
                .font(.caption)
                .foregroundColor(isMet ? .green : .gray)
        }
    }
}

#Preview {
    NavigationStack {
        RegisterScreen()
            .environmentObject(AuthManager())
    }
}
