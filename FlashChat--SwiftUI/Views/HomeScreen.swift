import SwiftUI

struct HomeScreen: View {
    @EnvironmentObject var navigationManager: NavigationManager
    @State private var isAnimating = false
    
    var body: some View {
        NavigationStack(path: $navigationManager.path) {
            ZStack {
                    // Background Gradient
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.orange.opacity(0.8),
                        Color.yellow.opacity(0.8)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Spacer()
                    
                        // Logo Section
                    logoSection
                    
                    Spacer()
                    
                        // Buttons Section
                    buttonsSection
                }
            }
            .navigationBarBackButtonHidden(true)
            .navigationDestination(for: AppScreen.self) { screen in
                switch screen {
                    case .home:
                        HomeScreen()
                    case .login:
                        LoginScreen()
                    case .register:
                        RegisterScreen()
                    case .chat:
                        ChatScreen()
                    
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                isAnimating = true
            }
        }
    }
    
        // MARK: - Logo Section
    private var logoSection: some View {
        VStack(spacing: 24) {
                // Animated Logo
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.4))
                    .frame(width: 160, height: 160)
                    .scaleEffect(isAnimating ? 1.1 : 1.0)
                Circle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 160, height: 160)
                    .scaleEffect(isAnimating ? 1.3 : 1.0)
                
                Image(systemName: "bolt.circle.fill")
                    .resizable()
                    .frame(width: 120, height: 120)
                    .foregroundStyle(gradient)
                    .shadow(color: .white.opacity(0.5), radius: 10, x: 0, y: 5)
            }
            
            VStack(spacing: 8) {
                Text("FlashChat")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.2), radius: 1, x: 0, y: 1)
                
                Text("Connect instantly with friends")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
            }
        }
    }
    
        // MARK: - Buttons Section
    private var buttonsSection: some View {
        VStack(spacing: 16) {
                // Login Button
            Button(action: {
                navigationManager.navigateTo(.login)
            }) {
                HStack(spacing: 12) {
                    Image(systemName: "person.badge.key.fill")
                        .font(.title3)
                    
                    Text("Log In")
                        .font(.headline)
                        .fontWeight(.bold)
                    
                    Spacer()
                    
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.title3)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .padding(.horizontal, 20)
                .background(Color.white.opacity(0.25))
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white, lineWidth: 2)
                )
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
            }
            
                // Sign Up Button
            Button(action: {
                navigationManager.navigateTo(.register)
            }) {
                HStack(spacing: 12) {
                    Image(systemName: "person.badge.plus.fill")
                        .font(.title3)
                    
                    Text("Sign Up")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Spacer()
                    
                    Image(systemName: "arrow.right.circle")
                        .font(.title3)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .padding(.horizontal, 20)
                .background(Color.white.opacity(0.15))
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.5), lineWidth: 2)
                )
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
            }
        }
        .padding(.horizontal, 32)
        .padding(.bottom, 60)
    }
}

#Preview {
    HomeScreen()
        .environmentObject(NavigationManager())
}
