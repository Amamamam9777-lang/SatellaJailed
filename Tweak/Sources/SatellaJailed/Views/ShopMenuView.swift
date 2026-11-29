import SwiftUI

// Дизайн: экран «Deals» по видео (UC Purchase / Materials Pack / Subscription и т.д.).
// Публичный интерфейс прежний: ShopMenuView(isShowing: Binding<Bool>), iOS 15+.
// Вёрстка в референсных пикселях кадра 848×384, масштабируется под любой экран.
// Оплата не выполняется: нажатие на цену открывает окно «Visual preview only».

private let refW: CGFloat = 848
private let refH: CGFloat = 384

private enum P {
    static let card    = Color(red: 0.23, green: 0.23, blue: 0.24)
    static let yellow  = Color(red: 1.00, green: 0.72, blue: 0.10)
    static let orange  = Color(red: 0.93, green: 0.45, blue: 0.10)
    static let navy    = Color(red: 0.16, green: 0.17, blue: 0.30)
    static let accent  = Color(red: 0.20, green: 0.30, blue: 0.85)
    static let red     = Color(red: 0.85, green: 0.15, blue: 0.20)
    static let ink     = Color(red: 0.16, green: 0.16, blue: 0.16)
    static let goldTop = Color(red: 1.00, green: 0.85, blue: 0.40)
    static let goldBot = Color(red: 0.70, green: 0.50, blue: 0.10)
}

@available(iOS 15, *)
private enum ShopSection: String, CaseIterable, Identifiable {
    case materials = "Materials Pack", growth = "Growth Pack", rebate = "Amazing Rebate"
    case uc = "UC Purchase", subscription = "Subscription", events = "Hot Events"
    case wow = "Purchase WOW Tokens", group = "Group Purchase", forge = "Mythic Forge"
    case gift = "Purchase Gift", path = "Prize Path", eventShop = "Event Shop"
    var id: String { rawValue }

    // порядок как в боковом меню видео (Event Shop вынесен в нижнюю кнопку)
    static let menuOrder: [ShopSection] = [.group, .forge, .gift, .path, .materials, .growth,
                                           .rebate, .uc, .subscription, .events, .wow]
    var isNew: Bool { [.forge, .gift, .path, .growth, .subscription, .group].contains(self) }
}

@available(iOS 15, *)
struct ShopMenuView: View {
    @Binding var isShowing: Bool
    @State private var selected: ShopSection = .uc
    @State private var priceInfo: String?

    var body: some View {
        GeometryReader { geo in
            let s = min(geo.size.width / refW, geo.size.height / refH)
            ZStack {
                Color.black
                ZStack(alignment: .topLeading) {
                    background(s)
                    content(s)
                    topBar(s)
                    sidebar(s)
                    eventShopButton(s)
                    if let info = priceInfo { priceOverlay(info, s) }
                }
                .frame(width: refW * s, height: refH * s)
                .clipped()
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
        .statusBarHidden(true)
    }

    // MARK: Фон
    private func background(_ s: CGFloat) -> some View {
        LinearGradient(colors: [Color(white: 0.93), Color(white: 0.82)], startPoint: .top, endPoint: .bottom)
            .overlay(alignment: .bottomLeading) {
                Image(systemName: "square.stack.3d.up.fill")
                    .resizable().scaledToFit()
                    .foregroundStyle(LinearGradient(colors: [.yellow.opacity(0.9), .orange.opacity(0.7)],
                                                    startPoint: .top, endPoint: .bottom))
                    .frame(width: 220 * s, height: 180 * s)
                    .opacity(0.55)
                    .offset(x: -30 * s, y: 40 * s)
            }
    }

    // MARK: Верхняя панель
    private func topBar(_ s: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            if selected == .uc || selected == .subscription || selected == .wow {
                HStack(spacing: 4 * s) {
                    Circle().fill(P.ink).frame(width: 26 * s, height: 26 * s)
                        .overlay(Image(systemName: "person.crop.circle").foregroundColor(.white).font(.system(size: 14 * s)))
                    Image(systemName: "cart.fill").font(.system(size: 8 * s))
                    Text("CLICK HERE !  ! OFFICIAL PAYMENT SAVES 10% OR MORE!")
                        .font(.system(size: 8 * s, weight: .heavy))
                    Image(systemName: "chevron.right").font(.system(size: 7 * s, weight: .bold))
                }
                .foregroundColor(P.ink)
                .position(x: 150 * s, y: 15 * s)
            } else if selected == .materials {
                HStack(spacing: 3 * s) {
                    Text("Returning Player Materials Pack Perk in effect (Ends on: 2026/12/24 14:07 (UTC+0))")
                        .font(.system(size: 6.5 * s, weight: .semibold))
                    Image(systemName: "questionmark.circle").font(.system(size: 7 * s))
                }
                .padding(.horizontal, 6 * s)
                .frame(height: 16 * s)
                .background(P.yellow)
                .foregroundColor(P.ink)
                .position(x: 160 * s, y: 16 * s)
            }

            HStack(spacing: 8 * s) {
                if selected == .materials || selected == .gift || selected == .forge {
                    currency("ticket.fill", "27", .purple, s)
                }
                currency("creditcard.fill", "0", P.ink, s)
                HStack(spacing: 3 * s) {
                    Image(systemName: "questionmark.circle").font(.system(size: 10 * s))
                    Text("Deals").font(.system(size: 12 * s, weight: .heavy))
                }
                Button { isShowing = false } label: {
                    Image(systemName: "xmark").font(.system(size: 16 * s, weight: .bold))
                        .frame(width: 26 * s, height: 26 * s)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .foregroundColor(P.ink)
            .position(x: 770 * s, y: 15 * s)
        }
    }

    private func currency(_ sym: String, _ v: String, _ c: Color, _ s: CGFloat) -> some View {
        HStack(spacing: 2 * s) {
            Image(systemName: sym).font(.system(size: 9 * s)).foregroundColor(c)
            Text(v).font(.system(size: 8 * s, weight: .bold))
        }
    }

    // MARK: Боковое меню
    private func sidebar(_ s: CGFloat) -> some View {
        ZStack {
            Rectangle().fill(Color.black.opacity(0.15))
                .frame(width: 1 * s, height: 300 * s)
                .position(x: 718 * s, y: 190 * s)

            ScrollViewReader { proxy in
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 8.5 * s) {
                        ForEach(ShopSection.menuOrder) { item in
                            sidebarItem(item, s).id(item)
                        }
                    }
                    .padding(.vertical, 6 * s)
                }
                .frame(width: 100 * s, height: 300 * s)
                .onAppear { proxy.scrollTo(selected, anchor: .center) }
            }
            .position(x: 770 * s, y: 190 * s)
        }
    }

    private func sidebarItem(_ item: ShopSection, _ s: CGFloat) -> some View {
        let isSel = item == selected
        return Button {
            withAnimation(.easeInOut(duration: 0.16)) { selected = item }
        } label: {
            ZStack {
                if isSel {
                    Rectangle().fill(P.navy)
                        .overlay(alignment: .leading) { Rectangle().fill(P.accent).frame(width: 3 * s) }
                }
                Text(item.rawValue)
                    .font(.system(size: 9.5 * s, weight: .semibold))
                    .lineLimit(2).minimumScaleFactor(0.7)
                    .multilineTextAlignment(.center)
                    .foregroundColor(isSel ? .white : P.ink)
                    .frame(width: 88 * s)
                if item.isNew {
                    Text("NEW")
                        .font(.system(size: 4 * s, weight: .heavy))
                        .padding(.horizontal, 3 * s).padding(.vertical, 1 * s)
                        .background(P.red).foregroundColor(.white)
                        .clipShape(Capsule())
                        .offset(x: 18 * s, y: -18 * s)
                }
            }
            .frame(width: 95 * s, height: 36 * s)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func eventShopButton(_ s: CGFloat) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.16)) { selected = .eventShop }
        } label: {
            HStack(spacing: 3 * s) {
                Image(systemName: "tag.fill").font(.system(size: 8 * s)).foregroundColor(.purple)
                Text("Event Shop").font(.system(size: 9 * s, weight: .bold))
                Image(systemName: "chevron.right").font(.system(size: 7 * s, weight: .bold))
            }
            .foregroundColor(P.ink)
            .frame(width: 90 * s, height: 20 * s)
            .background(Color.white)
            .overlay(Rectangle().stroke(Color.black.opacity(0.25), lineWidth: 0.5))
        }
        .buttonStyle(.plain)
        .position(x: 770 * s, y: 358 * s)
    }

    // MARK: Контент
    @ViewBuilder
    private func content(_ s: CGFloat) -> some View {
        switch selected {
        case .uc:
            ucPage(s, wow: false)
        case .wow:
            ucPage(s, wow: true)
        case .materials:
            materialsPage(s)
        case .subscription:
            subscriptionPage(s)
        case .gift:
            giftPage(s)
        case .forge:
            infoPage("Mythic Forge", "After downloading, you can view the rotating prize pools and collect materials such as Mythic Emblems to redeem rare cosmetic items. The prize pools are updated regularly, and continued participation lets you get your desired rewards faster.", "0.1MB", s)
        case .group:
            infoPage("Group Purchase", "Download now to enjoy group purchase and bargain deals, with tons of outfit and firearm gift packs for as low as 60%-95% off!\nAlso enjoy the exclusive perk of buying RP Point Cards at 90% off!", "2.4MB", s)
        case .path:
            infoPage("Prize Path", "After downloading, you can enter the Prize Path, build progress by completing event missions, and claim progress rewards. After unlocking the advanced path, you can also obtain exclusive outfits, weapon cosmetics, emotes, and materials.", "24.9MB", s)
        case .growth:
            infoPage("Growth Pack", "Special growth rewards. Level up to unlock more rewards from the Growth Pack.", "1.2MB", s)
        case .rebate:
            infoPage("Amazing Rebate", "Available limited-time rewards. Purchase UC to receive bonus rebates.", "0.8MB", s)
        case .events:
            infoPage("Hot Events", "Explore current events and collect event rewards.", "3.1MB", s)
        case .eventShop:
            infoPage("Event Shop", "Browse event items and redeem them with your event currency.", "5.0MB", s)
        }
    }

    // MARK: UC Purchase / WOW Tokens
    private struct Pack { let uc: String; let bonus: String?; let price: String; let ribbon: String?; let symbol: String }

    private let packs: [Pack] = [
        Pack(uc: "60",    bonus: nil,    price: "$0.99",  ribbon: "+45-1200", symbol: "banknote"),
        Pack(uc: "300+",  bonus: "25",   price: "$4.99",  ribbon: "+80-6000", symbol: "banknote.fill"),
        Pack(uc: "600+",  bonus: "60",   price: "$9.99",  ribbon: nil,        symbol: "square.stack.3d.up.fill"),
        Pack(uc: "1500+", bonus: "300",  price: "$24.99", ribbon: nil,        symbol: "square.stack.3d.up.fill"),
        Pack(uc: "3000+", bonus: "850",  price: "$49.99", ribbon: nil,        symbol: "square.stack.3d.up.fill"),
        Pack(uc: "6000+", bonus: "2100", price: "$99.99", ribbon: nil,        symbol: "square.stack.3d.up.fill"),
    ]

    private func ucPage(_ s: CGFloat, wow: Bool) -> some View {
        let xs: [CGFloat] = [293, 421, 550]
        let ys: [CGFloat] = [43, 200]
        return ZStack(alignment: .topLeading) {
            Image(wow ? "character_wow" : "character")   // ← положите арт персонажа в Assets
                .resizable().scaledToFit()
                .frame(width: 250 * s, height: 330 * s)
                .position(x: 150 * s, y: 190 * s)
            if wow {
                Text("WOW Tokens can only be used in WOW, and purchasing WOW Tokens will not add progress to UC purchase-related events.")
                    .font(.system(size: 6.5 * s, weight: .semibold))
                    .multilineTextAlignment(.center).foregroundColor(.white)
                    .padding(8 * s).frame(width: 150 * s)
                    .background(Color(red: 0.2, green: 0.45, blue: 0.8).opacity(0.85))
                    .position(x: 150 * s, y: 290 * s)
            } else {
                purchaseBonus(s)
            }
            ForEach(0..<6, id: \.self) { i in
                ucCard(packs[i], wow: wow, s)
                    .frame(width: 120 * s, height: 147 * s)
                    .position(x: (xs[i % 3] + 60) * s, y: (ys[i / 3] + 73.5) * s)
            }
        }
    }

    private func ucCard(_ p: Pack, wow: Bool, _ s: CGFloat) -> some View {
        VStack(spacing: 0) {
            if let r = p.ribbon {
                HStack(spacing: 2 * s) {
                    Text(r).font(.system(size: 9.5 * s, weight: .heavy))
                    Text("Return Exclusive").font(.system(size: 5 * s, weight: .bold))
                    Image(systemName: "chevron.right").font(.system(size: 6 * s, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity).frame(height: 19 * s)
                .background(P.orange)
            }
            ZStack {
                P.card
                Image(systemName: p.symbol)
                    .resizable().scaledToFit()
                    .foregroundStyle(LinearGradient(
                        colors: wow ? [Color(red: 0.6, green: 0.8, blue: 1), Color(red: 0.2, green: 0.4, blue: 0.8)]
                                    : [P.goldTop, P.goldBot],
                        startPoint: .top, endPoint: .bottom))
                    .frame(width: 68 * s, height: 55 * s)
                    .offset(y: p.ribbon == nil ? -4 * s : 0)
            }
            HStack(spacing: 2 * s) {
                Image(systemName: "circle.hexagongrid.fill").font(.system(size: 7 * s))
                Text(p.uc).font(.system(size: 9 * s, weight: .semibold))
                if let b = p.bonus {
                    Image(systemName: "circle.hexagongrid.fill").font(.system(size: 7 * s))
                    Text(b).font(.system(size: 9 * s, weight: .semibold))
                        .foregroundColor(Color(red: 1, green: 0.8, blue: 0.2))
                }
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity).frame(height: 18 * s)
            .background(P.card)

            Button { priceInfo = "\(p.uc)\(p.bonus.map { " +\($0)" } ?? "") \(wow ? "WOW" : "UC")  •  \(p.price)" } label: {
                Text(p.price)
                    .font(.system(size: 14 * s, weight: .heavy))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity).frame(height: 26 * s)
                    .background(LinearGradient(colors: [Color(red: 1, green: 0.78, blue: 0.2), P.yellow],
                                               startPoint: .top, endPoint: .bottom))
            }
            .buttonStyle(.plain)
        }
        .overlay(alignment: .top) {
            if p.ribbon == nil { Rectangle().fill(P.accent).frame(height: 1.5 * s) }
        }
    }

    private func purchaseBonus(_ s: CGFloat) -> some View {
        let rewards: [(String, String, String, Color)] = [
            ("60 UC", "Collect", "clock", Color(red: 0.1, green: 0.5, blue: 0.3)),
            ("120 UC", "Collect", "icloud.and.arrow.down", Color(red: 0.2, green: 0.15, blue: 0.3)),
            ("Any UC amount", "1000 → 180", "icloud.and.arrow.down", Color(red: 0.25, green: 0.15, blue: 0.35)),
        ]
        return ZStack(alignment: .topLeading) {
            Text("PURCHASE BONUS")
                .font(.system(size: 26 * s, weight: .black, design: .rounded)).italic()
                .foregroundStyle(LinearGradient(colors: [.orange, Color(red: 1, green: 0.6, blue: 0.1)],
                                                startPoint: .top, endPoint: .bottom))
                .position(x: 184 * s, y: 236 * s)
            Text("Available after purchasing UC")
                .font(.system(size: 8.5 * s, weight: .bold)).foregroundColor(.white)
                .shadow(color: .black.opacity(0.6), radius: 1)
                .position(x: 168 * s, y: 262 * s)
            ForEach(0..<3, id: \.self) { i in
                VStack(spacing: 0) {
                    ZStack {
                        rewards[i].3
                        Image(systemName: rewards[i].2).foregroundColor(.white.opacity(0.9)).font(.system(size: 14 * s))
                    }
                    .frame(height: 52 * s)
                    .overlay(alignment: .topLeading) {
                        if i < 2 {
                            Text("FREE").font(.system(size: 5 * s, weight: .heavy))
                                .padding(.horizontal, 2 * s).background(Color.green).foregroundColor(.white)
                        }
                    }
                    Text(rewards[i].1)
                        .font(.system(size: 7.5 * s, weight: .heavy)).foregroundColor(.white)
                        .frame(maxWidth: .infinity).frame(height: 14 * s)
                        .background(Color(red: 0.55, green: 0.40, blue: 0.10))
                    Text(rewards[i].0).font(.system(size: 5.5 * s)).foregroundColor(.white.opacity(0.8))
                }
                .frame(width: 52 * s)
                .position(x: (125 + CGFloat(i) * 60) * s, y: 308 * s)
            }
            Text("Subscription fee is not included.")
                .font(.system(size: 5 * s)).foregroundColor(.white.opacity(0.85))
                .position(x: 168 * s, y: 372 * s)
        }
    }

    // MARK: Materials Pack
    private struct MItem { let discount: String; let sub: String; let old: String?; let price: String }
    private struct MPanel { let title: String; let colors: [Color]; let items: [MItem] }

    private let panels: [MPanel] = [
        MPanel(title: "Upgradable Firearm Materials",
               colors: [Color(red: 0.05, green: 0.55, blue: 0.65), Color(red: 0.05, green: 0.20, blue: 0.35)],
               items: [MItem(discount: "-69%", sub: "Returning Pla 2/2", old: "1840", price: "568"),
                       MItem(discount: "-30%", sub: "Returning Pla 2/2", old: "180", price: "126")]),
        MPanel(title: "X-Suit Materials",
               colors: [Color(red: 0.30, green: 0.12, blue: 0.05), Color(red: 0.12, green: 0.08, blue: 0.20)],
               items: [MItem(discount: "-70%", sub: "Returning Pla 2/2", old: "1440", price: "432"),
                       MItem(discount: "-30%", sub: "Returning Pla 2/2", old: "120", price: "84")]),
        MPanel(title: "Mythic Emblem",
               colors: [Color(red: 0.75, green: 0.15, blue: 0.35), Color(red: 0.20, green: 0.08, blue: 0.25)],
               items: [MItem(discount: "-70%", sub: "Weekly Limit  1/1", old: nil, price: "$2.99"),
                       MItem(discount: "-30%", sub: "Returning Pla 2/2", old: "20", price: "14")]),
        MPanel(title: "",
               colors: [Color(red: 0.10, green: 0.45, blue: 0.55), Color(red: 0.08, green: 0.12, blue: 0.20)],
               items: [MItem(discount: "-70%", sub: "Returning Pla 2/2", old: "800", price: "240")]),
    ]

    private func materialsPage(_ s: CGFloat) -> some View {
        let frames: [(x: CGFloat, w: CGFloat)] = [(63, 182), (250, 183), (438, 183), (627, 80)]
        return ZStack(alignment: .topLeading) {
            ForEach(0..<4, id: \.self) { i in
                materialPanel(panels[i], s)
                    .frame(width: frames[i].w * s, height: 297 * s)
                    .position(x: (frames[i].x + frames[i].w / 2) * s, y: 198.5 * s)
            }
            HStack(spacing: 3 * s) {
                Text("Increase Purchase Limit").font(.system(size: 7.5 * s, weight: .semibold))
                Image(systemName: "chevron.right").font(.system(size: 7 * s))
            }
            .foregroundColor(.white)
            .position(x: 118 * s, y: 358 * s)

            HStack(spacing: 4 * s) {
                Text("VIP").font(.system(size: 7 * s, weight: .black)).foregroundColor(.yellow)
                Text("Materials Pack purchase limit").font(.system(size: 7 * s, weight: .semibold))
                Image(systemName: "questionmark.circle").font(.system(size: 8 * s))
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 9 * s, weight: .bold))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 6 * s)
            .frame(width: 175 * s, height: 28 * s)
            .background(LinearGradient(colors: [Color(red: 0.55, green: 0.10, blue: 0.20), Color(red: 0.35, green: 0.05, blue: 0.15)],
                                       startPoint: .leading, endPoint: .trailing))
            .position(x: 618 * s, y: 361 * s)
        }
    }

    private func materialPanel(_ p: MPanel, _ s: CGFloat) -> some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(colors: p.colors, startPoint: .top, endPoint: .bottom)
            Rectangle().stroke(Color.white.opacity(0.35), lineWidth: 1)
            VStack(spacing: 4 * s) {
                Text(p.title)
                    .font(.system(size: 11.5 * s, weight: .bold)).foregroundColor(.white)
                    .shadow(color: .black, radius: 2)
                HStack(spacing: 4 * s) {
                    ForEach(0..<p.items.count, id: \.self) { i in
                        materialItem(p.items[i], s)
                    }
                }
                .padding(.horizontal, 4 * s)
            }
            .padding(.bottom, 4 * s)
        }
    }

    private func materialItem(_ it: MItem, _ s: CGFloat) -> some View {
        VStack(spacing: 0) {
            ZStack(alignment: .topLeading) {
                LinearGradient(colors: [Color(red: 0.25, green: 0.15, blue: 0.45), Color(red: 0.15, green: 0.10, blue: 0.30)],
                               startPoint: .top, endPoint: .bottom)
                Text(it.discount)
                    .font(.system(size: 5.5 * s, weight: .heavy)).foregroundColor(.white)
                    .padding(.horizontal, 2 * s).background(P.red)
                Image(systemName: "shippingbox.fill")
                    .font(.system(size: 26 * s)).foregroundColor(.orange.opacity(0.9))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(height: 62 * s)
            Text(it.sub)
                .font(.system(size: 5.5 * s, weight: .semibold)).foregroundColor(.white)
                .frame(maxWidth: .infinity).frame(height: 10 * s)
                .background(Color.black.opacity(0.35))
            Button { priceInfo = "Materials Pack  •  \(it.price)" } label: {
                HStack(spacing: 2 * s) {
                    if let o = it.old {
                        Text(o).strikethrough().font(.system(size: 7 * s, weight: .bold)).foregroundColor(P.red)
                        Image(systemName: "circle.hexagongrid.fill").font(.system(size: 6 * s))
                    }
                    Text(it.price).font(.system(size: 8 * s, weight: .heavy))
                }
                .foregroundColor(P.ink)
                .frame(maxWidth: .infinity).frame(height: 16 * s)
                .background(Color(white: 0.92))
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: Subscription
    private func subscriptionPage(_ s: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            subCard(x: 67, title: "PRIME", mult: "×12.5", value: "Value 750", price: "US$0.99/mo",
                    accent: Color(red: 0.2, green: 0.75, blue: 0.85), s)
            subCard(x: 285, title: "PRIME PLUS", mult: "×15", value: "Value 9000", price: "US$9.99/mo",
                    accent: Color(red: 1, green: 0.8, blue: 0.2), s)
            Text("Subscribe to both Prime and Prime Plus for more benefits.")
                .font(.system(size: 6 * s)).foregroundColor(P.ink)
                .position(x: 150 * s, y: 35 * s)
            Text("Go to Cyber Subscription")
                .font(.system(size: 9 * s, weight: .bold)).foregroundColor(.black)
                .frame(width: 150 * s, height: 26 * s)
                .background(Color(red: 0.6, green: 0.95, blue: 0.2))
                .position(x: 142 * s, y: 349 * s)
        }
    }

    private func subCard(x: CGFloat, title: String, mult: String, value: String, price: String,
                         accent: Color, _ s: CGFloat) -> some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "crown.fill").foregroundColor(.white)
                Text(title).font(.system(size: 14 * s, weight: .heavy)).foregroundColor(.white)
                Spacer()
                VStack(alignment: .trailing, spacing: 0) {
                    Text(mult).font(.system(size: 20 * s, weight: .black)).foregroundColor(.black)
                    Text(value).font(.system(size: 6 * s, weight: .bold))
                }
            }
            .padding(.horizontal, 8 * s)
            .frame(height: 48 * s)
            .background(LinearGradient(colors: [P.navy, accent], startPoint: .leading, endPoint: .trailing))

            VStack(alignment: .leading, spacing: 6 * s) {
                Text("Subscribe to Immediately Get").font(.system(size: 7 * s, weight: .bold))
                HStack(spacing: 14 * s) {
                    Image(systemName: "circle.hexagongrid.fill").font(.system(size: 22 * s)).foregroundColor(P.ink)
                    Image(systemName: "bitcoinsign.circle.fill").font(.system(size: 22 * s)).foregroundColor(.orange)
                }
                Text("Subscription Perks").font(.system(size: 7 * s, weight: .bold))
                Text("Claimable Daily").font(.system(size: 7 * s, weight: .bold))
                Spacer(minLength: 0)
                Button { priceInfo = "\(title)  •  \(price)" } label: {
                    Text(price).font(.system(size: 9 * s, weight: .heavy)).foregroundColor(.black)
                        .frame(maxWidth: .infinity).frame(height: 22 * s)
                        .background(P.yellow)
                }
                .buttonStyle(.plain)
            }
            .padding(8 * s)
            .foregroundColor(P.ink)
            .background(Color.white)
        }
        .frame(width: 200 * s, height: 250 * s)
        .position(x: (x + 100) * s, y: 190 * s)
    }

    // MARK: Purchase Gift
    private func giftPage(_ s: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            Text("SUPERIOR PURCHASE GIFT")
                .font(.system(size: 26 * s, weight: .black)).foregroundColor(P.ink)
                .position(x: 190 * s, y: 50 * s)
            Text("2026/11/13 - 2026/11/30 (UTC+0)")
                .font(.system(size: 6.5 * s)).foregroundColor(P.ink)
                .position(x: 90 * s, y: 75 * s)
            Text("Total UC Purchased").font(.system(size: 11 * s, weight: .bold))
                .foregroundColor(P.ink).position(x: 80 * s, y: 100 * s)
            HStack(spacing: 0) {
                Text("0").foregroundColor(P.orange)
                Text("/36000").foregroundColor(P.ink)
            }
            .font(.system(size: 22 * s, weight: .heavy))
            .position(x: 70 * s, y: 122 * s)

            Rectangle().fill(Color.black.opacity(0.4)).frame(width: 540 * s, height: 1 * s)
                .position(x: 330 * s, y: 160 * s)
            ForEach(0..<4, id: \.self) { i in
                Text("\([0, 60, 180, 300][i])").font(.system(size: 6 * s)).foregroundColor(P.ink)
                    .position(x: (62 + CGFloat(i) * 120) * s, y: 150 * s)
                Rectangle().fill(P.card)
                    .overlay(Image(systemName: "gift.fill").font(.system(size: 22 * s)).foregroundColor(.red))
                    .frame(width: 98 * s, height: 98 * s)
                    .position(x: (115 + CGFloat(i) * 130) * s, y: 235 * s)
            }
            Text("Collect All")
                .font(.system(size: 9 * s, weight: .bold)).foregroundColor(.white.opacity(0.7))
                .frame(width: 100 * s, height: 22 * s)
                .background(Color.gray.opacity(0.5))
                .position(x: 480 * s, y: 354 * s)
        }
    }

    // MARK: Информационные страницы
    private func infoPage(_ title: String, _ text: String, _ size: String, _ s: CGFloat) -> some View {
        ZStack {
            Rectangle().fill(Color.black.opacity(0.55))
                .frame(width: 540 * s, height: 105 * s)
                .overlay(
                    VStack(spacing: 6 * s) {
                        Text(title).font(.system(size: 13 * s, weight: .bold))
                        Text(text)
                            .font(.system(size: 7 * s, weight: .medium))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24 * s)
                    }
                    .foregroundColor(.white)
                )
                .position(x: 335 * s, y: 192 * s)

            HStack(spacing: 3 * s) {
                Image(systemName: "arrow.down.circle").font(.system(size: 9 * s))
                Text(size).font(.system(size: 9 * s, weight: .heavy))
            }
            .foregroundColor(.black)
            .frame(width: 72 * s, height: 22 * s)
            .background(P.yellow)
            .position(x: 645 * s, y: 345 * s)
        }
    }

    // MARK: Окно с ценой (только превью, оплата не выполняется)
    private func priceOverlay(_ info: String, _ s: CGFloat) -> some View {
        ZStack {
            Color.black.opacity(0.48)
                .onTapGesture { priceInfo = nil }
            VStack(spacing: 9 * s) {
                HStack {
                    Text("ITEM DETAILS").font(.system(size: 10 * s, weight: .black)).tracking(1)
                    Spacer()
                    Button { priceInfo = nil } label: { Image(systemName: "xmark") }
                }
                Text(info).font(.system(size: 17 * s, weight: .black))
                Text("Visual preview only. No payment or purchase is processed.")
                    .font(.system(size: 8 * s, weight: .medium))
                    .multilineTextAlignment(.center).foregroundColor(.white.opacity(0.72))
                Button { priceInfo = nil } label: {
                    Text("Close").font(.system(size: 10 * s, weight: .black)).foregroundColor(P.ink)
                        .padding(.horizontal, 30 * s).padding(.vertical, 7 * s)
                        .background(P.yellow)
                }
                .buttonStyle(.plain)
            }
            .foregroundColor(.white)
            .padding(15 * s)
            .frame(width: 270 * s)
            .background(Color(red: 0.13, green: 0.14, blue: 0.15))
            .overlay(Rectangle().stroke(P.yellow.opacity(0.8), lineWidth: 1))
        }
    }
}

@available(iOS 15, *)
struct ShopMenuView_Previews: PreviewProvider {
    static var previews: some View {
        ShopMenuView(isShowing: .constant(true))
            .previewInterfaceOrientation(.landscapeLeft)
    }
}
