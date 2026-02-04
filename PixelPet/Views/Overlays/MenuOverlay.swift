import SwiftUI

/// Menu overlay sheet
struct MenuOverlay: View {
    @EnvironmentObject var viewModel: GameViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        MenuContentView(
            onStats: {
                dismiss()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    viewModel.showingStats = true
                }
            },
            onChat: {
                dismiss()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    viewModel.showingChat = true
                }
            },
            onSave: {
                viewModel.save()
                dismiss()
            },
            onRestart: {
                viewModel.restart()
                dismiss()
            },
            onClose: {
                dismiss()
            }
        )
        .equatable()
        .presentationDetents([.medium])
    }
}

/// Extracted content view for Menu to enable Equatable and prevent re-renders
struct MenuContentView: View, Equatable {
    let onStats: () -> Void
    let onChat: () -> Void
    let onSave: () -> Void
    let onRestart: () -> Void
    let onClose: () -> Void

    static func == (lhs: MenuContentView, rhs: MenuContentView) -> Bool {
        // Menu content is static, so we can ignore closure changes (which happen on parent re-render)
        // and treat all instances as equal to prevent body re-evaluation.
        return true
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.screenBackground
                    .opacity(0.95)
                    .ignoresSafeArea()
                
                VStack(spacing: 16) {
                    Text("MENU")
                        .font(.system(size: 20, weight: .bold, design: .monospaced))
                        .foregroundColor(AppTheme.Colors.screenText)
                    
                    VStack(spacing: 12) {
                        MenuButton(icon: "📊", text: "Stats", action: onStats)
                        
                        MenuButton(icon: "💬", text: "Chat", action: onChat)
                        
                        MenuButton(icon: "💾", text: "Save", action: onSave)
                        
                        MenuButton(icon: "🔄", text: "Restart", action: onRestart)
                    }
                    .padding()
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close", action: onClose)
                        .foregroundColor(AppTheme.Colors.screenText)
                }
            }
        }
    }
}

struct MenuButton: View {
    let icon: String
    let text: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(icon)
                    .font(.system(size: 16))
                Text(text)
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                Spacer()
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(AppTheme.Colors.screenBackground)
                    .shadow(color: .black.opacity(0.2), radius: 0, x: 0, y: 3)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(AppTheme.Colors.screenText.opacity(0.5), lineWidth: 2)
            )
        }
        .foregroundColor(AppTheme.Colors.screenText)
    }
}

#Preview {
    MenuOverlay()
        .environmentObject(GameViewModel())
}
