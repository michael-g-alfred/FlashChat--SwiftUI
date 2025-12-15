import SwiftUI
import FirebaseAuth

    // MARK: - MessageRow
struct MessageRow: View {
    let message: Message
    let currentUserEmail: String
    
    private var isCurrentUser: Bool {
        message.senderEmail == currentUserEmail
    }
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            if !isCurrentUser {
                avatarView(for: message.senderEmail, color: .yellow)
            }
            VStack(
                alignment: isCurrentUser ? .trailing : .leading,
                spacing: 4
            ) {
                Text(message.text)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(isCurrentUser ? Color.orange.opacity(0.5) : Color.yellow.opacity(0.5))
                    .foregroundColor(.black)
                    .cornerRadius(18)
                
                Text(message.timestamp.formatted(date: .omitted, time: .shortened))
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
            if isCurrentUser {
                avatarView(for: message.senderEmail, color: .orange)
            }
        }
        .frame(maxWidth: .infinity, alignment: isCurrentUser ? .trailing : .leading)
        .padding(.horizontal, 16)
    }
    
    private func avatarView(for email: String, color: Color) -> some View {
        Circle()
            .fill(color)
            .frame(width: 40, height: 40)
            .overlay(
                Text(String(email.prefix(2)).uppercased())
                    .foregroundColor(.white)
                    .font(.caption)
                    .fontWeight(.bold)
            )
    }
}

    // MARK: - ChatScreen
struct ChatScreen: View {
    @EnvironmentObject var authManager: AuthManager
    @StateObject private var dbManager = DbManager()
    @State private var showAttachmentMenu = false
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomLeading) {
                VStack(spacing: 0) {
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(spacing: 24) {
                                ForEach(dbManager.messages) { message in
                                    MessageRow(
                                        message: message,
                                        currentUserEmail: authManager.userEmail
                                    )
                                    .id(message.id)
                                }
                            }
                            .padding(.vertical, 8)
                        }
                        .onChange(of: dbManager.messages.count) { _, _ in
                            if let lastMessage = dbManager.messages.last {
                                withAnimation {
                                    proxy.scrollTo(lastMessage.id, anchor: .bottom)
                                }
                            }
                        }
                    }
                    messageInputBar
                }
                
                    // MARK: - // Attachment Menu
                if showAttachmentMenu {
                    VStack {
                        Spacer()
                        
                        AttachmentMenuView(
                            onFileTap: {
                                print("File selected")
                                showAttachmentMenu = false
                            },
                            onPhotosTap: {
                                print("Photos selected")
                                showAttachmentMenu = false
                            },
                            onContactTap: {
                                print("Contact selected")
                                showAttachmentMenu = false
                            },
                            onPollTap: {
                                print("Poll selected")
                                showAttachmentMenu = false
                            },
                            onEventTap: {
                                print("Event selected")
                                showAttachmentMenu = false
                            }
                        )
                        .frame(width: 280)
                        .padding(.leading, 16)
                        .padding(.bottom, 80)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                }
            }
            .background(Color.white)
            .navigationTitle("\(authManager.currentUserName)'s Chat")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Logout") {
                        authManager.signOut()
                    }
                    .foregroundColor(.red)
                }
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: showAttachmentMenu)
    }
    
    private var messageInputBar: some View {
        HStack(spacing: 8) {
            Button {
                showAttachmentMenu.toggle()
            } label: {
                ZStack {
                    Circle()
                        .fill(.white.opacity(0.3))
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: showAttachmentMenu ? "xmark.circle.fill" : "plus.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .foregroundColor(.white)
                        .frame(width: 36, height: 36)
                        .rotationEffect(.degrees(showAttachmentMenu ? 90: 0))
                }
            }
            .frame(width: 48, height: 48)
            TextField("Type a message...", text: $dbManager.messageText, axis: .vertical)
                .lineLimit(1...4)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .foregroundColor(.black)
                .background(Color.white.opacity(0.5))
                .cornerRadius(20)
                .onTapGesture {
                    if showAttachmentMenu {
                        showAttachmentMenu = false
                    }
                }
            Group {
                if dbManager.messageText.isEmpty {
                    ZStack {
                        Circle()
                            .fill(.white.opacity(0.3))
                            .frame(width: 48, height: 48)
                        
                        Image(systemName: "microphone.circle.fill")
                            .resizable()
                            .scaledToFit()
                            .foregroundColor(.white)
                            .frame(width: 36, height: 36)
                    }
                }
                else {
                    Button {
                        dbManager.sendMessage()
                    } label: {
                        ZStack {
                            Circle()
                                .fill(.white.opacity(0.3))
                                .frame(width: 48, height: 48)
                            
                            Image(systemName: "paperplane.circle.fill")
                                .resizable()
                                .scaledToFit()
                                .foregroundColor(.white)
                                .frame(width: 36, height: 36)
                        }
                    }
                    .disabled(dbManager.messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .frame(width: 48, height: 48)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(gradient)
    }
}

#Preview {
    let authManager = AuthManager()
    authManager.userEmail = "test@example.com"
    
    return ChatScreen()
        .environmentObject(authManager)
}
