import SwiftUI

struct LoginScreen: View {
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var navigationManager: NavigationManager
    @FocusState private var focusedField: Field?
   
    enum Field: Hashable {
        case email, password
    }
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 40) {
                    Spacer(minLength: 60)
                    
                    headerView
                    
                    inputFields
                    
                    loginButton
                    
                    divider
                    
                    signUpPrompt
                    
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
            Image(systemName: "person.badge.key.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .foregroundStyle(gradient)
            
            VStack(alignment: .center, spacing: 4){
                Text("Welcome Back")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(gradient)
                
                Text("Sign in to continue")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
        }
    }
    
        // MARK: - Input Fields
    private var inputFields: some View {
        VStack(spacing: 16) {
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
            .textContentType(.password)
            .focused($focusedField, equals: .password)
            .submitLabel(.done)
            .onSubmit {
                focusedField = nil
                authManager.signIn()
            }
            
                // Forgot Password (Optional)
            HStack {
                Spacer()
                Button(action: {
                        // TODO: Implement forgot password
                }) {
                    Text("Forgot Password?")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
            }
            .padding(.horizontal, 8)
        }
        .padding(.horizontal, 24)
    }
    
        // MARK: - Login Button
    private var loginButton: some View {
        Button(action: {
            focusedField = nil
            authManager.signIn()
        }) {
            Group {
                if authManager.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    HStack(spacing: 8) {
                        Text("Login")
                            .font(.headline)
                            .fontWeight(.bold)
                        
                        Image(systemName: "arrow.right.circle.fill")
                    }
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
    
        // MARK: - Sign Up Prompt
    private var signUpPrompt: some View {
        HStack(spacing: 4) {
            Text("Don't have an account?")
                .foregroundColor(.gray)
            
            Button(action: {
                navigationManager.navigateTo(.register)
            }) {
                Text("Sign Up")
                    .fontWeight(.semibold)
                    .foregroundStyle(gradient)
            }
        }
        .font(.subheadline)
    }
    
        // MARK: - Form Validation
    private var isFormValid: Bool {
        !authManager.email.isEmpty &&
        !authManager.password.isEmpty
    }
}

#Preview {
    NavigationStack {
        LoginScreen()
            .environmentObject(AuthManager())
            .environmentObject(NavigationManager())
    }
}
