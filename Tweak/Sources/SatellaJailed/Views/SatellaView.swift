import SwiftUI

@available(iOS 15, *)
struct SatellaShapeView: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let view = SatellaShape(frame: CGRect(origin: .zero, size: CGSize(width: 100, height: 100)))
        view.backgroundColor = .clear
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
}

@available(iOS 15, *)
struct SatellaView: View {
    @StateObject private var model: SatellaModel = .shared

    var body: some View {
        Button {
            model.isShowing = true
        } label: {
            ZStack {
                Circle()
                    .fill(Color(red: 0.80, green: 0.63, blue: 0.87).opacity(0.96))
                    .shadow(color: Color.purple.opacity(0.28), radius: 7, y: 2)
                SatellaShapeView()
                    .padding(6)
            }
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .frame(width: 33, height: 33)
        .fullScreenCover(isPresented: $model.isShowing) {
            ShopMenuView(isShowing: $model.isShowing)
                .preferredColorScheme(.dark)
                .background(Color.clear.ignoresSafeArea())
                .modifier(TransparentPreviewPresentation())
        }
    }
}

/// Keeps the overlay transparent outside its own shop surface.
@available(iOS 15, *)
private struct TransparentPreviewPresentation: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 16.4, *) {
            content.presentationBackground(.clear)
        } else {
            content.background(Color.clear.ignoresSafeArea())
        }
    }
}
