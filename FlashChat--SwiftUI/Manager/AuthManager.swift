import SwiftUI
import Foundation
import Combine
import FirebaseAuth
import FirebaseCore

@MainActor
class AuthManager: ObservableObject {
    
        // MARK: - User Input Fields
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var confirmPassword: String = ""
    @Published var userName: String = ""
    
        // MARK: - User Session State
    @Published var userEmail: String = ""
    @Published var currentUserId: String = ""
    @Published var isAuthenticated: Bool = false
    
        // MARK: - UI State
    @Published var isLoading: Bool = false
    @Published var alertMessage: String? = nil
    
    private var authStateHandler: AuthStateDidChangeListenerHandle?
    
    init() {
        registerAuthStateHandler()
    }
    
    deinit {
        if let handler = authStateHandler {
            Auth.auth().removeStateDidChangeListener(handler)
        }
    }
    
        // MARK: - Auth State Listener
    private func registerAuthStateHandler() {
        authStateHandler = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            guard let self = self else { return }
            Task { @MainActor in
                self.isAuthenticated = user != nil
                self.userEmail = user?.email ?? ""
                self.currentUserId = user?.uid ?? ""
            }
        }
    }
    
        // MARK: - Sign Up
    func signUp() {
        guard validateSignUp() else { return }
        
        isLoading = true
        
        Task {
            do {
                let authResult = try await Auth.auth().createUser(
                    withEmail: email,
                    password: password
                )
                
                    // Update display name
                let changeRequest = authResult.user.createProfileChangeRequest()
                changeRequest.displayName = userName
                try await changeRequest.commitChanges()
                
                    // Reset form
                resetForm()
                isLoading = false
                
            } catch {
                isLoading = false
                alertMessage = "Error: \(error.localizedDescription)"
            }
        }
    }
    
        // MARK: - Sign In
    func signIn() {
        guard validateSignIn() else { return }
        
        isLoading = true
        
        Task {
            do {
                _ = try await Auth.auth().signIn(
                    withEmail: email,
                    password: password
                )
                
                    // Reset form
                resetForm()
                isLoading = false
                
            } catch {
                isLoading = false
                alertMessage = "Error: \(error.localizedDescription)"
            }
        }
    }
    
        // MARK: - Sign Out
    func signOut() {
        do {
            try Auth.auth().signOut()
            resetAll()
        } catch {
            alertMessage = "Sign out error: \(error.localizedDescription)"
        }
    }
    
        // MARK: - Current User Name
    var currentUserName: String {
        Auth.auth().currentUser?.displayName ?? "User"
    }
    
        // MARK: - Validation
    private func validateSignUp() -> Bool {
        guard !email.isEmpty, !password.isEmpty, !userName.isEmpty else {
            alertMessage = "Please fill all fields."
            return false
        }
        guard password == confirmPassword else {
            alertMessage = "Passwords do not match."
            return false
        }
        guard password.count >= 6 else {
            alertMessage = "Password must be at least 6 characters."
            return false
        }
        return true
    }
    
    private func validateSignIn() -> Bool {
        guard !email.isEmpty, !password.isEmpty else {
            alertMessage = "Please fill all fields."
            return false
        }
        return true
    }
    
        // MARK: - Reset Functions
    private func resetForm() {
        email = ""
        password = ""
        confirmPassword = ""
        userName = ""
    }
    
    private func resetAll() {
        resetForm()
        userEmail = ""
        currentUserId = ""
        isAuthenticated = false
    }
}
