import SwiftUI

/// A clearly labelled, non-functional product preview.
/// It does not imitate an Apple confirmation sheet or invoke StoreKit.
@available(iOS 15, *)
struct PurchaseBannerView: View {
    let product: ShopProductPreview
    @Binding var isShowing: Bool

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black.opacity(0.72)
                    .ignoresSafeArea()
                    .onTapGesture { close() }

                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        HStack(spacing: 6) {
                            Image(systemName: "eye.fill")
                            Text("DEMO PREVIEW")
                        }
                        .font(.system(size: 9, weight: .black, design: .rounded))
                        .tracking(0.8)
                        .foregroundColor(Color(red: 1.0, green: 0.75, blue: 0.20))

                        Spacer()

                        Button(action: close) {
                            Image(systemName: "xmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 30, height: 30)
                                .background(Color.white.opacity(0.10), in: Circle())
                        }
                        .buttonStyle(.plain)
                    }

                    HStack(spacing: 13) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                .fill(product.accent.opacity(0.18))
                                .frame(width: 58, height: 58)
                            Image(systemName: product.symbol)
                                .font(.system(size: 27, weight: .semibold))
                                .foregroundColor(product.accent)
                        }

                        VStack(alignment: .leading, spacing: 5) {
                            Text(product.amount)
                                .font(.system(size: 17, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            Text(product.subtitle)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(.white.opacity(0.57))
                        }

                        Spacer(minLength: 6)
                    }

                    Rectangle()
                        .fill(Color.white.opacity(0.10))
                        .frame(height: 1)

                    HStack {
                        Text("Displayed price")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.64))
                        Spacer()
                        Text(product.price)
                            .font(.system(size: 19, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                    }

                    Text("This is a visual preview only. It does not contact the App Store, process a payment, or add UC to a game account.")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.white.opacity(0.58))
                        .fixedSize(horizontal: false, vertical: true)

                    Button(action: close) {
                        Text("Close preview")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(Color(red: 0.12, green: 0.13, blue: 0.14))
                            .frame(maxWidth: .infinity)
                            .frame(height: 42)
                            .background(
                                LinearGradient(
                                    colors: [Color(red: 1.0, green: 0.82, blue: 0.31), Color(red: 0.95, green: 0.64, blue: 0.08)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                            )
                    }
                    .buttonStyle(.plain)
                }
                .padding(18)
                .frame(maxWidth: 440)
                .background(
                    RoundedRectangle(cornerRadius: 19, style: .continuous)
                        .fill(Color(red: 0.13, green: 0.14, blue: 0.16))
                        .overlay {
                            RoundedRectangle(cornerRadius: 19, style: .continuous)
                                .stroke(Color.white.opacity(0.12), lineWidth: 1)
                        }
                )
                .shadow(color: .black.opacity(0.45), radius: 28, y: 12)
                .padding(.horizontal, 22)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .ignoresSafeArea()
        .transition(.opacity)
        .accessibilityAddTraits(.isModal)
    }

    private func close() {
        isShowing = false
    }
}

/// The preview model is intentionally separate from StoreKit products.
@available(iOS 15, *)
struct ShopProductPreview: Identifiable {
    let id: String
    let title: String
    let amount: String
    let price: String
    let subtitle: String
    let symbol: String
    let accent: Color
    var ribbon: String? = nil
}
