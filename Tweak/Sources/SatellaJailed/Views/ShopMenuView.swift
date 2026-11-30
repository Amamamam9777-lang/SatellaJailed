import SwiftUI

// ─────────────────────────────────────────────────────────────
//  ShopMenuView — экран «Deals» один в один по видео.
//  Фоны, иконки и аватар вырезаны из видео и лежат в ShopAssets.xcassets
//  (перетащите папку в проект Xcode, "Copy items if needed").
//  Вёрстка в референсных пикселях кадра 848×384, масштаб под любой экран.
//  Интерфейс прежний: ShopMenuView(isShowing: Binding<Bool>), iOS 15+.
//  Оплата не выполняется: цена открывает окно «Visual preview only».
// ─────────────────────────────────────────────────────────────

private let refW: CGFloat = 848
private let refH: CGFloat = 384

private enum P {
    static let card   = Color(red: 0.23, green: 0.23, blue: 0.24)
    static let yellow = Color(red: 1.00, green: 0.72, blue: 0.10)
    static let orange = Color(red: 0.93, green: 0.45, blue: 0.10)
    static let plate  = Color(white: 0.285)
    static let stripe = Color(red: 0.06, green: 0.06, blue: 0.91)
    static let red    = Color(red: 0.85, green: 0.15, blue: 0.20)
    static let ink    = Color(red: 0.16, green: 0.16, blue: 0.16)
    static let bonus  = Color(red: 1.00, green: 0.78, blue: 0.10)
}


// MARK: - Загрузка картинок
// Ищет картинку и в Assets, и просто файлом в проекте (в любой папке бандла).
private enum ShopImages {
    private static var cache: [String: UIImage] = [:]
    private static var reported = Set<String>()

    static func load(_ name: String) -> UIImage? {
        if let c = cache[name] { return c }
        if let d = ShopEmbedded.data(name), let img = UIImage(data: d) { cache[name] = img; return img }
        if let img = UIImage(named: name) { cache[name] = img; return img }
        let exts = ["jpg", "jpeg", "png"]
        for e in exts {
            if let p = Bundle.main.path(forResource: name, ofType: e),
               let img = UIImage(contentsOfFile: p) { cache[name] = img; return img }
        }
        if let root = Bundle.main.resourceURL,
           let en = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil) {
            for case let url as URL in en {
                if url.deletingPathExtension().lastPathComponent == name,
                   exts.contains(url.pathExtension.lowercased()),
                   let img = UIImage(contentsOfFile: url.path) { cache[name] = img; return img }
            }
        }
        if !reported.contains(name) {
            reported.insert(name)
            print("ShopMenuView: картинка не найдена в бандле: \(name) (.jpg/.png)")
        }
        return nil
    }
}

private struct ShopImage: View {
    let name: String
    var fit = false
    var body: some View {
        if let ui = ShopImages.load(name) {
            if fit { Image(uiImage: ui).resizable().scaledToFit() }
            else { Image(uiImage: ui).resizable() }
        } else {
            Color.clear
        }
    }
}

/// Узкий (condensed) шрифт, как в игре; если шрифта нет — системный.
private func cond(_ size: CGFloat, _ w: Font.Weight = .bold) -> Font {
    let name: String
    switch w {
    case .heavy, .black: name = "AvenirNextCondensed-Heavy"
    case .bold:          name = "AvenirNextCondensed-Bold"
    case .semibold:      name = "AvenirNextCondensed-DemiBold"
    default:             name = "AvenirNextCondensed-Medium"
    }
    return .custom(name, size: size)
}

@available(iOS 15, *)
private enum ShopSection: String, CaseIterable, Identifiable {
    case materials = "Materials Pack", growth = "Growth Pack", rebate = "Amazing Rebate"
    case uc = "UC Purchase", subscription = "Subscription", events = "Hot Events"
    case wow = "Purchase WOW Tokens", group = "Group Purchase", forge = "Mythic Forge"
    case gift = "Purchase Gift", path = "Prize Path", eventShop = "Event Shop"
    var id: String { rawValue }

    static let menuOrder: [ShopSection] = [.group, .forge, .gift, .path, .materials, .growth,
                                           .rebate, .uc, .subscription, .events, .wow]
    var isNew: Bool { [.forge, .gift, .path, .growth, .subscription, .group].contains(self) }
    var lightMenu: Bool { self == .path || self == .events }

    var background: String {
        switch self {
        case .uc: return "bg_uc"
        case .wow: return "bg_wow"
        case .materials: return "bg_materials"
        case .subscription: return "bg_subscription"
        case .gift: return "bg_gift"
        case .path: return "bg_path"
        case .events: return "bg_events"
        default: return "bg_plain"
        }
    }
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
                    LinearGradient(colors: [Color(white: 0.93), Color(white: 0.82)],
                                   startPoint: .top, endPoint: .bottom)
                        .frame(width: refW * s, height: refH * s)
                    ShopImage(name: selected.background)
                        .frame(width: refW * s, height: refH * s)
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

    // MARK: Верхняя панель
    private func topBar(_ s: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            if selected == .uc || selected == .wow {
                HStack(spacing: 4 * s) {
                    Image(systemName: "cart.fill").font(.system(size: 8 * s))
                    Text("CLICK HERE !  ! OFFICIAL PAYMENT SAVES 10% OR MORE!")
                        .font(cond(8.6 * s, .heavy))
                    Image(systemName: "chevron.right").font(.system(size: 7 * s, weight: .bold))
                }
                .foregroundColor(P.ink)
                .frame(width: 340 * s, height: 32 * s, alignment: .leading)
                .padding(.leading, 66 * s)
                ShopImage(name: "ic_avatar")
                    .frame(width: 36 * s, height: 36 * s)
                    .position(x: 50 * s, y: 22 * s)
            }

            HStack(spacing: 9 * s) {
                if selected != .uc && selected != .wow && selected != .subscription {
                    currency("ticket.fill", "27", .purple, s)
                }
                currency("creditcard.fill", "0", P.ink, s)
                HStack(spacing: 3 * s) {
                    Image(systemName: "questionmark.circle").font(.system(size: 10 * s))
                    Text("Deals").font(cond(14 * s, .heavy))
                }
                Button { isShowing = false } label: {
                    Image(systemName: "xmark").font(.system(size: 16 * s, weight: .bold))
                        .frame(width: 26 * s, height: 26 * s)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .foregroundColor(P.ink)
            .frame(width: 300 * s, height: 32 * s, alignment: .trailing)
            .padding(.leading, 524 * s)
        }
    }

    private func currency(_ sym: String, _ v: String, _ c: Color, _ s: CGFloat) -> some View {
        HStack(spacing: 2 * s) {
            Image(systemName: sym).font(.system(size: 9 * s)).foregroundColor(c)
            Text(v).font(cond(9 * s, .bold))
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
        let normal: Color = selected.lightMenu ? .white : P.ink
        return Button {
            withAnimation(.easeInOut(duration: 0.16)) { selected = item }
        } label: {
            ZStack {
                if isSel {
                    P.plate
                    HStack(spacing: 0) {
                        P.stripe.frame(width: 3 * s)
                        Spacer(minLength: 0)
                    }
                }
                Text(item.rawValue)
                    .font(cond(10.5 * s, .semibold))
                    .lineLimit(2).minimumScaleFactor(0.7)
                    .multilineTextAlignment(.center)
                    .foregroundColor(isSel ? .white : normal)
                    .shadow(color: selected.lightMenu && !isSel ? .black.opacity(0.7) : .clear, radius: 1)
                    .frame(width: 84 * s)
                if item.isNew {
                    Text("NEW")
                        .font(.system(size: 4 * s, weight: .heavy))
                        .padding(.horizontal, 3 * s).padding(.vertical, 1 * s)
                        .background(P.red).foregroundColor(.white)
                        .clipShape(Capsule())
                        .offset(x: 30 * s, y: -15 * s)
                }
            }
            .frame(width: 95 * s, height: 36 * s)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func eventShopButton(_ s: CGFloat) -> some View {
        ZStack {
            Rectangle().fill(Color.white)
            Rectangle().stroke(Color.black.opacity(0.25), lineWidth: 0.5 * s)
            HStack(spacing: 3 * s) {
                Image(systemName: "tag.fill").font(.system(size: 8 * s)).foregroundColor(.purple)
                Text("Event Shop").font(cond(10 * s, .bold))
                Image(systemName: "chevron.right").font(.system(size: 7 * s, weight: .bold))
            }
            .foregroundColor(P.ink)
        }
        .frame(width: 90 * s, height: 20 * s)
        .fixedSize()
        .contentShape(Rectangle())
        .onTapGesture { withAnimation(.easeInOut(duration: 0.16)) { selected = .eventShop } }
        .position(x: 770 * s, y: 358 * s)
    }

    // MARK: Контент
    @ViewBuilder
    private func content(_ s: CGFloat) -> some View {
        switch selected {
        case .uc:           packGrid(s, wow: false)
        case .wow:          packGrid(s, wow: true)
        case .materials:    materialsOverlay(s)
        case .subscription: subscriptionOverlay(s)
        case .gift, .events: EmptyView()          // страница целиком в фоне
        case .path:
            downloadButton("24.9MB", s)           // плашка уже в фоне
        case .forge:
            infoPlate("Mythic Forge", "After downloading, you can view the rotating prize pools and collect materials such as Mythic Emblems to redeem rare cosmetic items. The prize pools are updated regularly, and continued participation lets you get your desired rewards faster.", "0.1MB", s)
        case .group:
            infoPlate("Group Purchase", "Download now to enjoy group purchase and bargain deals, with tons of outfit and firearm gift packs for as low as 60%-95% off!\nAlso enjoy the exclusive perk of buying RP Point Cards at 90% off!", "2.4MB", s)
        case .growth:
            infoPlate("Growth Pack", "Special growth rewards. Level up to unlock more rewards from the Growth Pack.", "1.2MB", s)
        case .rebate:
            infoPlate("Amazing Rebate", "Available limited-time rewards. Purchase UC to receive bonus rebates.", "0.8MB", s)
        case .eventShop:
            infoPlate("Event Shop", "Browse event items and redeem them with your event currency.", "5.0MB", s)
        }
    }

    // MARK: UC Purchase / WOW Tokens — сетка 3×2
    private struct Pack { let uc: String; let bonus: String?; let price: String; let ribbon: String? }

    private let packs: [Pack] = [
        Pack(uc: "60",    bonus: nil,    price: "$0.99",  ribbon: "+45-1200"),
        Pack(uc: "300+",  bonus: "25",   price: "$4.99",  ribbon: "+80-6000"),
        Pack(uc: "600+",  bonus: "60",   price: "$9.99",  ribbon: nil),
        Pack(uc: "1500+", bonus: "300",  price: "$24.99", ribbon: nil),
        Pack(uc: "3000+", bonus: "850",  price: "$49.99", ribbon: nil),
        Pack(uc: "6000+", bonus: "2100", price: "$99.99", ribbon: nil),
    ]

    private func packGrid(_ s: CGFloat, wow: Bool) -> some View {
        let xs: [CGFloat] = [293, 421, 550]
        let ys: [CGFloat] = [43, 200]
        return ZStack(alignment: .topLeading) {
            ForEach(0..<6, id: \.self) { i in
                packCard(i, wow: wow, s)
                    .frame(width: 120 * s, height: 147 * s)
                    .position(x: (xs[i % 3] + 60) * s, y: (ys[i / 3] + 73.5) * s)
            }
        }
    }

    private func packCard(_ i: Int, wow: Bool, _ s: CGFloat) -> some View {
        let p = packs[i]
        let hasRibbon = !wow && p.ribbon != nil
        let trending = wow && i == 3
        let iconTop: CGFloat = (hasRibbon || (wow && i >= 3)) ? 22 : 6
        let coin = wow ? "ic_coin_wow" : "ic_coin_uc"
        return ZStack(alignment: .topLeading) {
            P.card
            ShopImage(name: "\(wow ? "ic_wow" : "ic_uc")_\(i + 1)")
                .frame(width: 108 * s, height: (100 - iconTop) * s)
                .offset(x: 6 * s, y: iconTop * s)

            if !hasRibbon && !trending {
                P.stripe.frame(height: 1.5 * s)
            }

            if hasRibbon, let r = p.ribbon {
                HStack(spacing: 2 * s) {
                    Text(r).font(cond(13 * s, .heavy))
                    Text("Return Exclusive").font(.system(size: 5 * s, weight: .bold))
                    Image(systemName: "chevron.right").font(.system(size: 6 * s, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(width: 120 * s, height: 19 * s)
                .background(P.orange)
            }
            if trending {
                Text("Trending")
                    .font(cond(9 * s, .bold)).foregroundColor(.white)
                    .padding(.leading, 4 * s)
                    .frame(width: 120 * s, height: 15 * s, alignment: .leading)
                    .background(P.orange)
            }

            // строка количества
            HStack(spacing: 2 * s) {
                ShopImage(name: coin, fit: true).frame(width: 15 * s, height: 11 * s)
                Text(p.uc).font(cond(12 * s, .semibold)).foregroundColor(Color(white: 0.9))
                if let b = p.bonus {
                    ShopImage(name: coin, fit: true).frame(width: 15 * s, height: 11 * s)
                    Text(b).font(cond(12 * s, .semibold)).foregroundColor(P.bonus)
                }
            }
            .frame(width: 120 * s, height: 18 * s)
            .offset(y: 104 * s)

            // цена
            Button { priceInfo = "\(p.uc)\(p.bonus.map { " +\($0)" } ?? "") \(wow ? "WOW" : "UC")  •  \(p.price)" } label: {
                Text(p.price)
                    .font(cond(20 * s, .heavy)).foregroundColor(.black)
                    .frame(width: 120 * s, height: 26 * s)
                    .background(LinearGradient(colors: [Color(red: 1, green: 0.78, blue: 0.2), P.yellow],
                                               startPoint: .top, endPoint: .bottom))
            }
            .buttonStyle(.plain)
            .offset(y: 121 * s)
        }
    }

    // MARK: Materials Pack — страница в фоне, поверх кнопки цен
    private func materialsOverlay(_ s: CGFloat) -> some View {
        let strips: [(CGFloat, CGFloat, String)] = [
            (82, 68, "Upgradable Firearm Materials  •  568"), (160, 66, "Upgradable Firearm Materials  •  126"),
            (270, 67, "X-Suit Materials  •  432"),             (347, 66, "X-Suit Materials  •  84"),
            (458, 68, "Mythic Emblem  •  $2.99"),              (535, 67, "Mythic Emblem  •  14"),
            (646, 62, "Materials Pack  •  240"),
        ]
        return ZStack(alignment: .topLeading) {
            ForEach(0..<strips.count, id: \.self) { i in
                Button { priceInfo = strips[i].2 } label: { Color.clear }
                    .buttonStyle(.plain)
                    .frame(width: strips[i].1 * s, height: 22 * s)
                    .position(x: (strips[i].0 + strips[i].1 / 2) * s, y: 318 * s)
            }
            Button { priceInfo = "Materials Pack purchase limit" } label: { Color.clear }
                .buttonStyle(.plain)
                .frame(width: 170 * s, height: 28 * s)
                .position(x: 616 * s, y: 361 * s)
        }
    }

    // MARK: Subscription — страница в фоне, поверх кнопки
    private func subscriptionOverlay(_ s: CGFloat) -> some View {
        let btns: [(CGRect, String)] = [
            (CGRect(x: 164, y: 300, width: 98, height: 19), "PRIME  •  US$0.99/mo"),
            (CGRect(x: 470, y: 300, width: 98, height: 18), "PRIME PLUS  •  US$9.99/mo"),
            (CGRect(x: 294, y: 336, width: 162, height: 32), "Cyber Subscription"),
        ]
        return ZStack(alignment: .topLeading) {
            ForEach(0..<btns.count, id: \.self) { i in
                Button { priceInfo = btns[i].1 } label: { Color.clear }
                    .buttonStyle(.plain)
                    .frame(width: btns[i].0.width * s, height: btns[i].0.height * s)
                    .position(x: btns[i].0.midX * s, y: btns[i].0.midY * s)
            }
        }
    }

    // MARK: Плашка с описанием (Mythic Forge, Group Purchase, ...)
    private func infoPlate(_ title: String, _ text: String, _ size: String, _ s: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            VStack(spacing: 7 * s) {
                Text(title).font(cond(17 * s, .bold))
                Text(text)
                    .font(cond(9.5 * s, .semibold))
                    .multilineTextAlignment(.center)
                    .lineSpacing(1 * s)
                    .padding(.horizontal, 60 * s)
            }
            .foregroundColor(.white)
            .frame(width: 640 * s, height: 102 * s)
            .background(
                LinearGradient(stops: [
                    .init(color: .black.opacity(0), location: 0),
                    .init(color: .black.opacity(0.54), location: 0.08),
                    .init(color: .black.opacity(0.54), location: 0.92),
                    .init(color: .black.opacity(0), location: 1)],
                    startPoint: .leading, endPoint: .trailing)
            )
            .position(x: 365 * s, y: 178 * s)
            downloadButton(size, s)
        }
    }

    private func downloadButton(_ size: String, _ s: CGFloat) -> some View {
        Button { priceInfo = "Download  •  \(size)" } label: {
            HStack(spacing: 3 * s) {
                Image(systemName: "icloud.and.arrow.down").font(.system(size: 10 * s, weight: .bold))
                Text(size).font(cond(12 * s, .heavy))
            }
            .foregroundColor(.black)
            .frame(width: 97 * s, height: 25 * s)
            .background(LinearGradient(colors: [Color(red: 1, green: 0.78, blue: 0.2), P.yellow],
                                       startPoint: .top, endPoint: .bottom))
            .overlay(Rectangle().stroke(Color.white.opacity(0.6), lineWidth: 0.7 * s))
        }
        .buttonStyle(.plain)
        .position(x: 657.5 * s, y: 355.5 * s)
    }

    // MARK: Окно с ценой (только превью, оплата не выполняется)
    private func priceOverlay(_ info: String, _ s: CGFloat) -> some View {
        ZStack {
            Color.black.opacity(0.48)
                .onTapGesture { priceInfo = nil }
            VStack(spacing: 9 * s) {
                HStack {
                    Text("ITEM DETAILS").font(cond(12 * s, .heavy)).tracking(1)
                    Spacer()
                    Button { priceInfo = nil } label: { Image(systemName: "xmark") }
                }
                Text(info).font(cond(20 * s, .heavy))
                Text("Visual preview only. No payment or purchase is processed.")
                    .font(.system(size: 8 * s, weight: .medium))
                    .multilineTextAlignment(.center).foregroundColor(.white.opacity(0.72))
                Button { priceInfo = nil } label: {
                    Text("Close").font(cond(12 * s, .heavy)).foregroundColor(P.ink)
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
