import Foundation

struct Message: Identifiable, Codable {
    var id: String = UUID().uuidString
    let senderEmail: String
    let text: String
    let timestamp: Date
    let status: MessageStatus
}

enum MessageStatus: String, Codable {
    case sending
    case sent
    case delivered
    case read
    case failed
}
