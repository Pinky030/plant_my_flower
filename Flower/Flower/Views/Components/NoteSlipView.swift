import SwiftUI

struct NoteSlipView: View {
    let message: String
    let title: String
    let dismissTitle: String
    let textColor: Color
    let onDismiss: () -> Void

    @State private var appeared = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.28)
                .ignoresSafeArea()
                .onTapGesture(perform: onDismiss)

            VStack(spacing: 16) {
                Text(title)
                    .font(.custom("Georgia", size: 18).weight(.semibold))
                    .foregroundStyle(textColor.opacity(0.7))

                Text(message)
                    .font(.custom("Georgia", size: 22))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(textColor)
                    .padding(.horizontal, 8)

                Button(dismissTitle, action: onDismiss)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(textColor)
                    .padding(.top, 8)
            }
            .padding(28)
            .frame(maxWidth: 320)
            .background(
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(Color(hex: "#FFF8E7")!)
                    .shadow(color: .black.opacity(0.18), radius: 18, y: 10)
            )
            .rotationEffect(.degrees(appeared ? -1.5 : 4))
            .scaleEffect(appeared ? 1 : 0.86)
            .opacity(appeared ? 1 : 0)
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.78)) {
                appeared = true
            }
        }
    }
}
