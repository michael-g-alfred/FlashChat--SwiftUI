import SwiftUI

    // MARK: - Menu Item Model
struct AttachmentMenuItem: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let iconColor: Color
    let action: () -> Void
}

    // MARK: - Main Menu View
struct AttachmentMenuView: View {
    let onFileTap: () -> Void
    let onPhotosTap: () -> Void
    let onContactTap: () -> Void
    let onPollTap: () -> Void
    let onEventTap: () -> Void
    
    private var menuItems: [AttachmentMenuItem] {
        [
            AttachmentMenuItem(
                icon: "folder.fill",
                title: "File",
                iconColor: .orange,
                action: onFileTap
            ),
            AttachmentMenuItem(
                icon: "photo.fill",
                title: "Photos & videos",
                iconColor: .orange,
                action: onPhotosTap
            ),
            AttachmentMenuItem(
                icon: "person.circle.fill",
                title: "Contact",
                iconColor: .orange,
                action: onContactTap
            ),
            AttachmentMenuItem(
                icon: "list.bullet",
                title: "Poll",
                iconColor: .orange,
                action: onPollTap
            ),
            AttachmentMenuItem(
                icon: "calendar",
                title: "Event",
                iconColor: .orange,
                action: onEventTap
            )
        ]
    }
    
    var body: some View {
        VStack(spacing: 0) {
            ForEach(menuItems) { item in
                AttachmentMenuItemView(item: item)
            }
        }
        .background(gradient)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
    }
}

    // MARK: - Menu Item Component
struct AttachmentMenuItemView: View {
    let item: AttachmentMenuItem
    
    var body: some View {
        Button(action: item.action) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(item.iconColor)
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: item.icon)
                        .resizable()
                        .scaledToFit()
                        .foregroundColor(.white)
                        .frame(width: 22, height: 22)
                }
                
                Text(item.title)
                    .font(.title3).bold()
                    .foregroundColor(.white)
                
                Spacer()
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 16)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    AttachmentMenuView(
        onFileTap: { },
        onPhotosTap: { },
        onContactTap: { },
        onPollTap: { },
        onEventTap: { }
    )
}
