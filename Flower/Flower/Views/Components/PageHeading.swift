import SwiftUI

/// Page titles share the home heading position and the Settings heading's bold weight.
struct PageHeading: View {
    let title: String
    var subtitle: String? = nil
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(color)
            if let subtitle {
                Text(subtitle)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(color.opacity(0.55))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

enum PageHeadingLayout {
    static let horizontalPadding: CGFloat = 24
    static let topPadding: CGFloat = 16
    static let bottomPadding: CGFloat = 8
}
