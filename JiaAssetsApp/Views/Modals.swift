import SwiftUI
import UIKit

struct BottomSheet<Content: View>: View {
    let isPresented: Bool
    let height: CGFloat
    let content: Content

    init(isPresented: Bool, height: CGFloat, @ViewBuilder content: () -> Content) {
        self.isPresented = isPresented
        self.height = height
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            VStack(spacing: 0) {
                Capsule()
                    .fill(Color(uiColor: .tertiaryLabel))
                    .frame(width: 32, height: 4)
                    .padding(.top, 10)
                    .padding(.bottom, 8)
                content
            }
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(Color(uiColor: .systemBackground))
            .cornerRadius(32, corners: [.topLeft, .topRight])
            .offset(y: isPresented ? 0 : height)
            .animation(.easeOut(duration: 0.24), value: isPresented)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}
