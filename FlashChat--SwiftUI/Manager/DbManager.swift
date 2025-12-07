import Foundation
import Combine
import FirebaseAuth
import FirebaseFirestore

@MainActor
class DbManager: ObservableObject {
    
    @Published var messages: [Message] = []
    @Published var messageText: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?
    
    init() {
        setupMessageListener()
    }
    
    deinit {
        listener?.remove()
    }
    
        // MARK: - Send Message
    func sendMessage() {
        guard let messageSender = Auth.auth().currentUser?.email,
              !messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        else { return }
        
        let trimmedMessage = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        let newMessage = Message(
            senderEmail: messageSender,
            text: trimmedMessage,
            timestamp: Date(),
            status: .sending
        )
        
            // Optimistic update
        let tempId = newMessage.id
        messages.append(newMessage)
        messageText = ""
        
        Task {
            do {
                _ = try db.collection("messages").addDocument(from: newMessage)
                    // Update status to sent
                if let index = messages.firstIndex(where: { $0.id == tempId }) {
                    messages[index] = Message(
                        id: tempId,
                        senderEmail: newMessage.senderEmail,
                        text: newMessage.text,
                        timestamp: newMessage.timestamp,
                        status: .sent
                    )
                }
            } catch {
                    // Remove failed message
                messages.removeAll { $0.id == tempId }
                errorMessage = "Failed to send message: \(error.localizedDescription)"
            }
        }
    }
    
        // MARK: - Setup Listener
    private func setupMessageListener() {
        listener = db.collection("messages")
            .order(by: "timestamp", descending: false)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                
                if let error = error {
                    self.errorMessage = "Error fetching messages: \(error.localizedDescription)"
                    return
                }
                
                guard let documents = snapshot?.documents else { return }
                
                Task { @MainActor in
                    do {
                        let fetchedMessages = try documents.compactMap { doc in
                            try doc.data(as: Message.self)
                        }
                        
                            // Only update if different (avoid unnecessary UI updates)
                        if self.messages.map(\.id) != fetchedMessages.map(\.id) {
                            self.messages = fetchedMessages
                        }
                    } catch {
                        self.errorMessage = "Error decoding messages: \(error.localizedDescription)"
                    }
                }
            }
    }
}
