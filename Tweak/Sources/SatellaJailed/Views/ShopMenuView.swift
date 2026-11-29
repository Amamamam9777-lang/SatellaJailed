import SwiftUI

@available(iOS 15, *)
private enum ShopSection: String, CaseIterable, Identifiable {
    case materialsPack
    case growthPack
    case amazingRebate
    case ucPurchase
    case subscription
    case hotEvents
    case wowTokens
    case groupPurchase
    case mythicForge
    case purchaseGift
    case prizePath
    case eventShop

    var id: String { rawValue }

    var title: String {
        switch self {
        case .groupPurchase: return "Group Purchase"
        case .mythicForge: return "Mythic Forge"
        case .purchaseGift: return "Purchase Gift"
        case .prizePath: return "Prize Path"
        case .materialsPack: return "Materials Pack"
        case .growthPack: return "Growth Pack"
        case .amazingRebate: return "Amazing Rebate"
        case .ucPurchase: return "UC Purchase"
        case .subscription: return "Subscription"
        case .hotEvents: return "Hot Events"
        case .wowTokens: return "Purchase WOW Tokens"
        case .eventShop: return "Event Shop"
        }
    }

    var symbol: String {
        switch self {
        case .groupPurchase: return "person.2.fill"
        case .mythicForge: return "flame.fill"
        case .purchaseGift: return "gift.fill"
        case .prizePath: return "map.fill"
        case .materialsPack: return "shippingbox.fill"
        case .growthPack: return "chart.line.uptrend.xyaxis"
        case .amazingRebate: return "percent"
        case .ucPurchase: return "diamond.fill"
        case .subscription: return "crown.fill"
        case .hotEvents: return "sparkles"
        case .wowTokens: return "ticket.fill"
        case .eventShop: return "bag.fill"
        }
    }

    var badge: String? {
        switch self {
        case .groupPurchase, .mythicForge, .purchaseGift, .prizePath, .growthPack, .wowTokens:
            return "NEW"
        default:
            return nil
        }
    }
}

@available(iOS 15, *)
struct ShopMenuView: View {
    @Binding var isShowing: Bool
    @State private var selectedSection: ShopSection = .ucPurchase
    @State private var selectedProduct: ShopProductPreview?

    private let gold = Color(red: 1.00, green: 0.72, blue: 0.12)
    private let ink = Color(red: 0.11, green: 0.12, blue: 0.14)

    var body: some View {
        GeometryReader { geometry in
            let landscape = geometry.size.width > geometry.size.height

            ZStack {
                background

                VStack(spacing: 10) {
                    header

                    if landscape {
                        HStack(spacing: 12) {
                            sectionContent(landscape: true)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)

                            landscapeSidebar
                                .frame(width: min(154, geometry.size.width * 0.19))
                        }
                    } else {
                        portraitNavigation
                        sectionContent(landscape: false)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
                .padding(.horizontal, landscape ? 15 : 12)
                .padding(.top, landscape ? 8 : 10)
                .padding(.bottom, landscape ? 10 : 14)

                if let product = selectedProduct {
                    PurchaseBannerView(
                        product: product,
                        isShowing: Binding(
                            get: { selectedProduct != nil },
                            set: { showing in
                                if !showing { selectedProduct = nil }
                            }
                        )
                    )
                    .zIndex(10)
                    .transition(.opacity.combined(with: .scale(scale: 0.97)))
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .animation(.easeInOut(duration: 0.20), value: selectedProduct?.id)
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
    }

    private var background: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.12, green: 0.14, blue: 0.17),
                    Color(red: 0.20, green: 0.20, blue: 0.20),
                    Color(red: 0.09, green: 0.10, blue: 0.12)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(gold.opacity(0.10))
                .frame(width: 300, height: 300)
                .blur(radius: 70)
                .offset(x: -220, y: 170)

            Circle()
                .fill(Color.cyan.opacity(0.07))
                .frame(width: 280, height: 280)
                .blur(radius: 75)
                .offset(x: 260, y: -160)
        }
        .ignoresSafeArea()
    }

    private var header: some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(gold.gradient)
                    .frame(width: 35, height: 35)
                Image(systemName: "gamecontroller.fill")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(ink)
            }

            VStack(alignment: .leading, spacing: 1) {
                Text("STORE")
                    .font(.system(size: 16, weight: .black, design: .rounded))
                    .tracking(1.2)
                    .foregroundColor(.white)
                Text("IN-GAME SHOP PREVIEW")
                    .font(.system(size: 8, weight: .bold, design: .rounded))
                    .tracking(1.1)
                    .foregroundColor(.white.opacity(0.52))
            }

            Spacer(minLength: 8)

            HStack(spacing: 5) {
                Image(systemName: "diamond.fill")
                    .foregroundColor(gold)
                Text("DEMO")
                    .foregroundColor(.white)
            }
            .font(.system(size: 10, weight: .heavy, design: .rounded))
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(Color.white.opacity(0.09), in: Capsule())
            .overlay(Capsule().stroke(Color.white.opacity(0.13), lineWidth: 1))

            Button {
                isShowing = false
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 34, height: 34)
                    .background(Color.white.opacity(0.10), in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close shop preview")
        }
        .padding(.horizontal, 3)
        .frame(height: 42)
    }

    private var landscapeSidebar: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 5) {
                ForEach(ShopSection.allCases) { section in
                    sectionButton(section, compact: true)
                }

            }
        }
        .padding(7)
        .background(Color.black.opacity(0.22), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.08), lineWidth: 1))
    }

    private var portraitNavigation: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 7) {
                ForEach(ShopSection.allCases) { section in
                    sectionButton(section, compact: false)
                        .frame(width: 128)
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func sectionButton(_ section: ShopSection, compact: Bool) -> some View {
        let isSelected = selectedSection == section

        return Button {
            withAnimation(.easeInOut(duration: 0.18)) {
                selectedSection = section
            }
        } label: {
            HStack(spacing: compact ? 7 : 6) {
                Image(systemName: section.symbol)
                    .font(.system(size: compact ? 12 : 11, weight: .bold))
                    .foregroundColor(isSelected ? ink : gold)
                    .frame(width: 17)

                Text(section.title)
                    .font(.system(size: compact ? 10 : 10, weight: isSelected ? .heavy : .semibold))
                    .foregroundColor(isSelected ? ink : .white.opacity(0.88))
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)

                Spacer(minLength: 0)

                if section.badge != nil && compact {
                    Text("NEW")
                        .font(.system(size: 6, weight: .black))
                        .foregroundColor(ink)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                        .background(gold, in: Capsule())
                }
            }
            .padding(.horizontal, compact ? 8 : 9)
            .frame(maxWidth: .infinity, minHeight: compact ? 34 : 34)
            .background {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(isSelected ? gold : Color.white.opacity(0.055))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(isSelected ? Color.white.opacity(0.22) : Color.white.opacity(0.04), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func sectionContent(landscape: Bool) -> some View {
        Group {
            if selectedSection == .ucPurchase {
                ucPurchaseContent(landscape: landscape)
            } else {
                standardSectionContent(landscape: landscape)
            }
        }
        .padding(landscape ? 10 : 9)
        .background(Color.black.opacity(0.20), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 15).stroke(Color.white.opacity(0.08), lineWidth: 1))
    }

    private func ucPurchaseContent(landscape: Bool) -> some View {
        GeometryReader { geometry in
            if landscape {
                HStack(spacing: 10) {
                    bonusPanel
                        .frame(width: max(175, geometry.size.width * 0.29))
                    ucProductGrid(columns: 3, landscape: true)
                }
            } else {
                VStack(spacing: 9) {
                    bonusPanel
                        .frame(height: 105)
                    ucProductGrid(columns: 2, landscape: false)
                }
            }
        }
    }

    private var bonusPanel: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(
                colors: [
                    Color(red: 0.43, green: 0.28, blue: 0.12),
                    Color(red: 0.18, green: 0.17, blue: 0.16),
                    Color(red: 0.09, green: 0.10, blue: 0.12)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Image(systemName: "sparkles")
                .font(.system(size: 120, weight: .ultraLight))
                .foregroundColor(gold.opacity(0.16))
                .rotationEffect(.degrees(-15))
                .offset(x: 62, y: -20)

            VStack(alignment: .leading, spacing: 7) {
                Text("SPECIAL OFFER")
                    .font(.system(size: 9, weight: .black, design: .rounded))
                    .tracking(1.8)
                    .foregroundColor(gold)

                Text("PURCHASE\nBONUS")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .lineSpacing(-3)

                Text("Explore available UC bundles")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.white.opacity(0.68))
                    .lineLimit(2)

                Spacer(minLength: 0)

                HStack(spacing: 5) {
                    Image(systemName: "info.circle.fill")
                    Text("VISUAL DEMO")
                }
                .font(.system(size: 8, weight: .heavy))
                .foregroundColor(ink)
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(gold, in: Capsule())
            }
            .padding(14)
        }
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.10), lineWidth: 1))
    }

    private func ucProductGrid(columns: Int, landscape: Bool) -> some View {
        let gridColumns = Array(repeating: GridItem(.flexible(), spacing: 8), count: columns)

        return ScrollView(showsIndicators: false) {
            LazyVGrid(columns: gridColumns, spacing: 8) {
                ForEach(ucProducts) { product in
                    ucProductTile(product, landscape: landscape)
                }
            }
            .padding(.vertical, 1)
        }
    }

    private func ucProductTile(_ product: ShopProductPreview, landscape: Bool) -> some View {
        VStack(spacing: 0) {
            HStack {
                if let ribbon = product.ribbon {
                    Text(ribbon)
                        .font(.system(size: 7, weight: .black))
                        .foregroundColor(ink)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 4)
                        .lineLimit(1)
                        .minimumScaleFactor(0.55)
                        .background(gold, in: RoundedRectangle(cornerRadius: 4))
                }
                Spacer(minLength: 0)
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundColor(.white.opacity(0.48))
            }
            .frame(height: 18)
            .padding(.horizontal, 7)
            .padding(.top, 5)

            Spacer(minLength: 2)

            Image(systemName: product.symbol)
                .font(.system(size: landscape ? 31 : 28, weight: .semibold))
                .symbolRenderingMode(.palette)
                .foregroundStyle(product.accent, gold.opacity(0.78))
                .shadow(color: gold.opacity(0.18), radius: 8, y: 3)

            Text(product.amount)
                .font(.system(size: landscape ? 10 : 11, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .padding(.top, 5)

            Spacer(minLength: 4)

            Button {
                selectedProduct = product
            } label: {
                HStack {
                    Text("DEMO PRICE")
                        .font(.system(size: 7, weight: .black))
                        .foregroundColor(ink.opacity(0.72))
                    Spacer(minLength: 2)
                    Text(product.price)
                        .font(.system(size: landscape ? 13 : 14, weight: .black, design: .rounded))
                        .foregroundColor(ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                .padding(.horizontal, 8)
                .frame(height: landscape ? 29 : 32)
                .frame(maxWidth: .infinity)
                .background(gold.gradient)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Preview price \(product.price) for \(product.amount)")
        }
        .frame(maxWidth: .infinity)
        .frame(height: landscape ? 139 : 140)
        .background(Color(red: 0.19, green: 0.20, blue: 0.22))
        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 9).stroke(Color.white.opacity(0.13), lineWidth: 1))
    }

    private func standardSectionContent(landscape: Bool) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(selectedSection.title.uppercased())
                        .font(.system(size: landscape ? 17 : 15, weight: .black, design: .rounded))
                        .tracking(0.8)
                        .foregroundColor(.white)
                    Text(sectionSubtitle)
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(.white.opacity(0.56))
                        .lineLimit(1)
                }
                Spacer()
                Text("PREVIEW")
                    .font(.system(size: 8, weight: .black))
                    .foregroundColor(gold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(gold.opacity(0.12), in: Capsule())
            }

            if selectedSection == .purchaseGift {
                giftProgress
            }

            let columnsCount = gridColumnCount(landscape: landscape)
            let gridColumns = Array(repeating: GridItem(.flexible(), spacing: 9), count: columnsCount)

            ScrollView(showsIndicators: false) {
                LazyVGrid(columns: gridColumns, spacing: 9) {
                    ForEach(sectionProducts) { product in
                        informationalTile(product, landscape: landscape)
                    }
                }
                .padding(.vertical, 1)
            }
        }
    }

    private var giftProgress: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text("Total UC purchased")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundColor(.white.opacity(0.70))
                Spacer()
                Text("0 / 36,000")
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .foregroundColor(gold)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.13))
                    Capsule().fill(gold).frame(width: max(2, proxy.size.width * 0.012))
                }
            }
            .frame(height: 6)
        }
        .padding(9)
        .background(Color.black.opacity(0.20), in: RoundedRectangle(cornerRadius: 9))
    }

    private func informationalTile(_ product: ShopProductPreview, landscape: Bool) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [product.accent.opacity(0.35), product.accent.opacity(0.08), Color.black.opacity(0.16)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Image(systemName: product.symbol)
                    .font(.system(size: landscape ? 38 : 32, weight: .medium))
                    .foregroundColor(product.accent)
                    .shadow(color: product.accent.opacity(0.20), radius: 9, y: 3)
            }
            .frame(height: landscape ? 92 : 75)

            Text(product.title)
                .font(.system(size: landscape ? 11 : 10, weight: .heavy))
                .foregroundColor(.white)
                .lineLimit(2)
                .minimumScaleFactor(0.78)

            Text(product.subtitle)
                .font(.system(size: 8, weight: .medium))
                .foregroundColor(.white.opacity(0.56))
                .lineLimit(1)

            HStack {
                Text(product.amount)
                    .font(.system(size: 8, weight: .bold))
                    .foregroundColor(gold)
                Spacer(minLength: 2)
                Text("DETAILS")
                    .font(.system(size: 7, weight: .black))
                    .foregroundColor(.white.opacity(0.48))
            }
        }
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(red: 0.17, green: 0.18, blue: 0.20))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.10), lineWidth: 1))
    }

    private func gridColumnCount(landscape: Bool) -> Int {
        switch selectedSection {
        case .materialsPack: return landscape ? 4 : 2
        case .subscription, .hotEvents: return 2
        default: return landscape ? 3 : 2
        }
    }

    private var sectionSubtitle: String {
        switch selectedSection {
        case .groupPurchase: return "Team up and explore group rewards"
        case .mythicForge: return "A preview of forge materials and rewards"
        case .purchaseGift: return "Milestone rewards in this demo layout"
        case .prizePath: return "Explore the reward path"
        case .materialsPack: return "Featured materials and event bundles"
        case .growthPack: return "Progression bundles"
        case .amazingRebate: return "Rebate offers and reward tiers"
        case .ucPurchase: return "UC bundles"
        case .subscription: return "Prime membership previews"
        case .hotEvents: return "Limited-time event cards"
        case .wowTokens: return "WOW token offers"
        case .eventShop: return "Featured event items"
        }
    }

    private var ucProducts: [ShopProductPreview] {
        [
            ShopProductPreview(id: "uc-60", title: "60 UC", amount: "60 UC", price: "$0.99", subtitle: "Starter bundle", symbol: "diamond.fill", accent: Color(red: 0.93, green: 0.78, blue: 0.40), ribbon: "+45–1200 Return Exclusive"),
            ShopProductPreview(id: "uc-325", title: "325 UC", amount: "300 + 25 UC", price: "$4.99", subtitle: "Bonus bundle", symbol: "diamond.inset.filled", accent: Color(red: 0.95, green: 0.78, blue: 0.39), ribbon: "+80–6000 Return Exclusive"),
            ShopProductPreview(id: "uc-660", title: "660 UC", amount: "600 + 60 UC", price: "$9.99", subtitle: "Popular bundle", symbol: "square.stack.3d.up.fill", accent: Color(red: 0.94, green: 0.72, blue: 0.31)),
            ShopProductPreview(id: "uc-1800", title: "1,800 UC", amount: "1,500 + 300 UC", price: "$24.99", subtitle: "Value bundle", symbol: "square.stack.3d.up.fill", accent: Color(red: 0.96, green: 0.77, blue: 0.37)),
            ShopProductPreview(id: "uc-3850", title: "3,850 UC", amount: "3,000 + 850 UC", price: "$49.99", subtitle: "Large bundle", symbol: "shippingbox.fill", accent: Color(red: 0.97, green: 0.79, blue: 0.39)),
            ShopProductPreview(id: "uc-8100", title: "8,100 UC", amount: "6,000 + 2,100 UC", price: "$99.99", subtitle: "Mega bundle", symbol: "cube.transparent.fill", accent: Color(red: 0.98, green: 0.81, blue: 0.43))
        ]
    }

    private var sectionProducts: [ShopProductPreview] {
        switch selectedSection {
        case .groupPurchase:
            return [
                ShopProductPreview(id: "group-1", title: "Group Rewards", amount: "TEAM BONUS", price: "Preview", subtitle: "Invite friends", symbol: "person.3.fill", accent: .cyan),
                ShopProductPreview(id: "group-2", title: "Shared Goal", amount: "MILESTONE", price: "Preview", subtitle: "Work together", symbol: "flag.fill", accent: .orange),
                ShopProductPreview(id: "group-3", title: "Bonus Crate", amount: "REWARD", price: "Preview", subtitle: "Group milestone", symbol: "gift.fill", accent: .purple)
            ]
        case .mythicForge:
            return [
                ShopProductPreview(id: "forge-1", title: "Mythic Emblem", amount: "MATERIAL", price: "Preview", subtitle: "Forge material", symbol: "hexagon.fill", accent: .pink),
                ShopProductPreview(id: "forge-2", title: "Forge Core", amount: "RARE ITEM", price: "Preview", subtitle: "Upgrade material", symbol: "flame.fill", accent: .orange),
                ShopProductPreview(id: "forge-3", title: "Crystal Shard", amount: "MATERIAL", price: "Preview", subtitle: "Event resource", symbol: "diamond.fill", accent: .purple)
            ]
        case .purchaseGift:
            return [
                ShopProductPreview(id: "gift-1", title: "First Milestone", amount: "REWARD 01", price: "Preview", subtitle: "Milestone gift", symbol: "gift.fill", accent: .orange),
                ShopProductPreview(id: "gift-2", title: "Bonus Milestone", amount: "REWARD 02", price: "Preview", subtitle: "Progress reward", symbol: "shippingbox.fill", accent: .cyan),
                ShopProductPreview(id: "gift-3", title: "Special Gift", amount: "REWARD 03", price: "Preview", subtitle: "Premium reward", symbol: "crown.fill", accent: .purple)
            ]
        case .prizePath:
            return [
                ShopProductPreview(id: "path-1", title: "Path Reward", amount: "LEVEL 01", price: "Preview", subtitle: "Starter reward", symbol: "map.fill", accent: .cyan),
                ShopProductPreview(id: "path-2", title: "Elite Reward", amount: "LEVEL 10", price: "Preview", subtitle: "Advanced reward", symbol: "medal.fill", accent: .orange),
                ShopProductPreview(id: "path-3", title: "Final Reward", amount: "LEVEL 30", price: "Preview", subtitle: "Track completion", symbol: "trophy.fill", accent: .pink)
            ]
        case .materialsPack:
            return [
                ShopProductPreview(id: "mat-1", title: "Upgradable Firearm Materials", amount: "MATERIALS", price: "Preview", subtitle: "Upgrade resources", symbol: "bolt.shield.fill", accent: .cyan),
                ShopProductPreview(id: "mat-2", title: "X-Suit Materials", amount: "X-SUIT", price: "Preview", subtitle: "Suit resources", symbol: "crown.fill", accent: .orange),
                ShopProductPreview(id: "mat-3", title: "Mythic Emblem", amount: "MYTHIC", price: "Preview", subtitle: "Emblem resources", symbol: "hexagon.fill", accent: .pink),
                ShopProductPreview(id: "mat-4", title: "Vehicle Materials", amount: "VEHICLE", price: "Preview", subtitle: "Vehicle resources", symbol: "car.side.fill", accent: .mint)
            ]
        case .growthPack:
            return [
                ShopProductPreview(id: "growth-1", title: "Starter Growth Pack", amount: "STARTER", price: "Preview", subtitle: "Starter rewards", symbol: "leaf.fill", accent: .mint),
                ShopProductPreview(id: "growth-2", title: "Advanced Growth Pack", amount: "ADVANCED", price: "Preview", subtitle: "Progress rewards", symbol: "chart.line.uptrend.xyaxis", accent: .cyan),
                ShopProductPreview(id: "growth-3", title: "Elite Growth Pack", amount: "ELITE", price: "Preview", subtitle: "Premium rewards", symbol: "crown.fill", accent: .orange)
            ]
        case .amazingRebate:
            return [
                ShopProductPreview(id: "rebate-1", title: "Weekly Rebate", amount: "WEEKLY", price: "Preview", subtitle: "Weekly offer", symbol: "percent", accent: .mint),
                ShopProductPreview(id: "rebate-2", title: "Return Bonus", amount: "RETURN", price: "Preview", subtitle: "Return offer", symbol: "arrow.uturn.backward", accent: .orange),
                ShopProductPreview(id: "rebate-3", title: "Special Rebate", amount: "SPECIAL", price: "Preview", subtitle: "Limited offer", symbol: "sparkles", accent: .pink)
            ]
        case .subscription:
            return [
                ShopProductPreview(id: "prime-1", title: "Prime", amount: "150 UC / MONTH", price: "Preview", subtitle: "Daily benefits", symbol: "crown.fill", accent: .mint),
                ShopProductPreview(id: "prime-2", title: "Prime Plus", amount: "BONUS BENEFITS", price: "Preview", subtitle: "Extra benefits", symbol: "crown.leadinghalf.filled", accent: .orange)
            ]
        case .hotEvents:
            return [
                ShopProductPreview(id: "event-1", title: "Featured UC Event", amount: "BONUS OFFER", price: "Preview", subtitle: "Event information", symbol: "sparkles", accent: .orange),
                ShopProductPreview(id: "event-2", title: "Coming Soon", amount: "NEW EVENT", price: "Preview", subtitle: "Stay tuned", symbol: "calendar.badge.clock", accent: .cyan)
            ]
        case .wowTokens:
            return [
                ShopProductPreview(id: "wow-1", title: "WOW Token Pack", amount: "TOKEN PACK", price: "Preview", subtitle: "Token bundle", symbol: "ticket.fill", accent: .purple),
                ShopProductPreview(id: "wow-2", title: "Creator Bundle", amount: "CREATOR", price: "Preview", subtitle: "Creator rewards", symbol: "person.crop.square.filled.and.at.rectangle", accent: .cyan),
                ShopProductPreview(id: "wow-3", title: "Event Tokens", amount: "EVENT", price: "Preview", subtitle: "Event currency", symbol: "seal.fill", accent: .orange)
            ]
        case .eventShop:
            return [
                ShopProductPreview(id: "shop-1", title: "Featured Item", amount: "FEATURED", price: "Preview", subtitle: "Event selection", symbol: "bag.fill", accent: .orange),
                ShopProductPreview(id: "shop-2", title: "Mystery Crate", amount: "CRATE", price: "Preview", subtitle: "Mystery rewards", symbol: "shippingbox.fill", accent: .purple),
                ShopProductPreview(id: "shop-3", title: "Special Reward", amount: "LIMITED", price: "Preview", subtitle: "Event reward", symbol: "gift.fill", accent: .mint)
            ]
        case .ucPurchase:
            return []
        }
    }
}
