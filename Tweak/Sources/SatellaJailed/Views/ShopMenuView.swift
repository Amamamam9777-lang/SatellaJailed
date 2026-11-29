import SwiftUI

// MARK: - Референс
// Все размеры сняты с кадра видео 848×384 (landscape).
// Вёрстка идёт в "референсных пикселях" и масштабируется под любой экран,
// поэтому пропорции совпадают с видео на любом iPhone/iPad.

private let refW: CGFloat = 848
private let refH: CGFloat = 384

// MARK: - Цвета (сняты с кадров)
extension Color {
    static let dealsBG       = Color(red: 0.90, green: 0.90, blue: 0.90)
    static let dealsCard     = Color(red: 0.23, green: 0.23, blue: 0.24)
    static let dealsYellow   = Color(red: 1.00, green: 0.72, blue: 0.10)
    static let dealsOrange   = Color(red: 0.93, green: 0.45, blue: 0.10)
    static let dealsNavy     = Color(red: 0.16, green: 0.17, blue: 0.30)
    static let dealsAccent   = Color(red: 0.20, green: 0.30, blue: 0.85)
    static let dealsRed      = Color(red: 0.85, green: 0.15, blue: 0.20)
    static let dealsText     = Color(red: 0.16, green: 0.16, blue: 0.16)
}

// MARK: - Модели
enum DealsTab: String, CaseIterable, Identifiable {
    case mythicForge = "Mythic Forge"
    case purchaseGift = "Purchase Gift"
    case prizePath = "Prize Path"
    case materialsPack = "Materials Pack"
    case growthPack = "Growth Pack"
    case amazingRebate = "Amazing Rebate"
    case ucPurchase = "UC Purchase"
    case subscription = "Subscription"
    case hotEvents = "Hot Events"
    case purchaseWOW = "Purchase WOW"
    case groupPurchase = "Group Purchase"

    var id: String { rawValue }
    var isNew: Bool {
        [.mythicForge, .purchaseGift, .prizePath, .growthPack, .subscription, .groupPurchase].contains(self)
    }
}

struct UCPack: Identifiable {
    let id = UUID()
    let ucText: String
    let bonus: String?
    let price: String
    let ribbon: String?
    let symbol: String
}

struct MaterialPanel: Identifiable {
    let id = UUID()
    let title: String
    let colors: [Color]
    let items: [(discount: String, sub: String, old: String?, price: String)]
}

private let ucPacks: [UCPack] = [
    .init(ucText: "60",   bonus: nil,   price: "$0.99",  ribbon: "+45-1200",  symbol: "banknote"),
    .init(ucText: "300+", bonus: "25",  price: "$4.99",  ribbon: "+80-6000",  symbol: "banknote.fill"),
    .init(ucText: "600+", bonus: "60",  price: "$9.99",  ribbon: nil,         symbol: "square.stack.3d.up.fill"),
    .init(ucText: "1500+",bonus: "300", price: "$24.99", ribbon: nil,         symbol: "square.stack.3d.up.fill"),
    .init(ucText: "3000+",bonus: "850", price: "$49.99", ribbon: nil,         symbol: "square.stack.3d.up.fill"),
    .init(ucText: "6000+",bonus: "2100",price: "$99.99", ribbon: nil,         symbol: "square.stack.3d.up.fill"),
]

private let materialPanels: [MaterialPanel] = [
    .init(title: "Upgradable Firearm Materials",
          colors: [Color(red: 0.05, green: 0.55, blue: 0.65), Color(red: 0.05, green: 0.20, blue: 0.35)],
          items: [("-69%", "Returning Pla 2/2", "1840", "568"), ("-30%", "Returning Pla 2/2", "180", "126")]),
    .init(title: "X-Suit Materials",
          colors: [Color(red: 0.30, green: 0.12, blue: 0.05), Color(red: 0.12, green: 0.08, blue: 0.20)],
          items: [("-70%", "Returning Pla 2/2", "1440", "432"), ("-30%", "Returning Pla 2/2", "120", "84")]),
    .init(title: "Mythic Emblem",
          colors: [Color(red: 0.75, green: 0.15, blue: 0.35), Color(red: 0.20, green: 0.08, blue: 0.25)],
          items: [("-70%", "Weekly Limit  1/1", nil, "$2.99"), ("-30%", "Returning Pla 2/2", "20", "14")]),
    .init(title: "",
          colors: [Color(red: 0.10, green: 0.45, blue: 0.55), Color(red: 0.08, green: 0.12, blue: 0.20)],
          items: [("-70%", "Returning Pla 2/2", "800", "240")]),
]

// MARK: - Корневой экран
struct DealsShopView: View {
    @State private var tab: DealsTab = .ucPurchase

    var body: some View {
        GeometryReader { geo in
            let s = min(geo.size.width / refW, geo.size.height / refH)
            ZStack(alignment: .topLeading) {
                background
                content(tab: tab, s: s)
                TopBar(tab: tab, s: s)
                SideMenu(selected: $tab, s: s)
                EventShopButton(s: s)
            }
            .frame(width: refW * s, height: refH * s)
            .clipped()
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
        .background(Color.black)
        .ignoresSafeArea()
        .statusBarHidden(true)
    }

    private var background: some View {
        LinearGradient(colors: [Color(white: 0.93), Color(white: 0.82)],
                       startPoint: .top, endPoint: .bottom)
            .overlay(alignment: .bottomLeading) {
                // золотые стопки UC в левом нижнем углу
                Image(systemName: "square.stack.3d.up.fill")
                    .resizable().scaledToFit()
                    .foregroundStyle(LinearGradient(colors: [.yellow.opacity(0.9), .orange.opacity(0.7)],
                                                    startPoint: .top, endPoint: .bottom))
                    .frame(width: 220, height: 180)
                    .opacity(0.55)
                    .offset(x: -30, y: 40)
            }
    }

    @ViewBuilder
    private func content(tab: DealsTab, s: CGFloat) -> some View {
        switch tab {
        case .ucPurchase:
            UCPurchasePage(s: s)
        case .materialsPack:
            MaterialsPackPage(s: s)
        case .subscription:
            SubscriptionPage(s: s)
        case .mythicForge:
            InfoPage(title: "Mythic Forge",
                     text: "After downloading, you can view the rotating prize pools and collect materials such as Mythic Emblems to redeem rare cosmetic items. The prize pools are updated regularly, and continued participation lets you get your desired rewards faster.",
                     size: "0.1MB", s: s)
        case .groupPurchase:
            InfoPage(title: "Group Purchase",
                     text: "Download now to enjoy group purchase and bargain deals, with tons of outfit and firearm gift packs for as low as 60%-95% off!\nAlso enjoy the exclusive perk of buying RP Point Cards at 90% off!",
                     size: "2.4MB", s: s)
        case .prizePath:
            InfoPage(title: "Prize Path",
                     text: "After downloading, you can enter the Prize Path, build progress by completing event missions, and claim progress rewards. After unlocking the advanced path, you can also obtain exclusive outfits, weapon cosmetics, emotes, and materials.",
                     size: "24.9MB", s: s)
        case .purchaseGift:
            PurchaseGiftPage(s: s)
        default:
            UCPurchasePage(s: s)
        }
    }
}

// MARK: - Верхняя панель
private struct TopBar: View {
    let tab: DealsTab
    let s: CGFloat

    var body: some View {
        ZStack(alignment: .topLeading) {
            // слева: промо-строка
            if tab == .ucPurchase || tab == .subscription {
                HStack(spacing: 4 * s) {
                    Circle().fill(Color.dealsText).frame(width: 26 * s, height: 26 * s)
                        .overlay(Image(systemName: "person.crop.circle").foregroundColor(.white).font(.system(size: 14 * s)))
                    Image(systemName: "cart.fill").font(.system(size: 8 * s))
                    Text("CLICK HERE !  ! OFFICIAL PAYMENT SAVES 10% OR MORE!")
                        .font(.system(size: 8 * s, weight: .heavy))
                    Image(systemName: "chevron.right").font(.system(size: 7 * s, weight: .bold))
                }
                .foregroundColor(.dealsText)
                .position(x: 150 * s, y: 15 * s)
            } else if tab == .materialsPack {
                HStack(spacing: 3 * s) {
                    Text("Returning Player Materials Pack Perk in effect (Ends on: 2026/12/24 14:07 (UTC+0))")
                        .font(.system(size: 6.5 * s, weight: .semibold))
                    Image(systemName: "questionmark.circle").font(.system(size: 7 * s))
                }
                .padding(.horizontal, 6 * s)
                .frame(height: 16 * s)
                .background(Color.dealsYellow)
                .foregroundColor(.dealsText)
                .position(x: 160 * s, y: 16 * s)
            }

            // справа: валюта + Deals + крестик
            HStack(spacing: 8 * s) {
                if tab == .materialsPack || tab == .purchaseGift {
                    currency("ticket.fill", "27", .purple)
                    currency("creditcard.fill", "0", .dealsText)
                } else {
                    currency("creditcard.fill", "0", .dealsText)
                }
                HStack(spacing: 3 * s) {
                    Image(systemName: "questionmark.circle").font(.system(size: 10 * s))
                    Text("Deals").font(.system(size: 12 * s, weight: .heavy))
                }
                Image(systemName: "xmark")
                    .font(.system(size: 16 * s, weight: .bold))
            }
            .foregroundColor(.dealsText)
            .position(x: 770 * s, y: 15 * s)
        }
    }

    private func currency(_ sym: String, _ v: String, _ c: Color) -> some View {
        HStack(spacing: 2 * s) {
            Image(systemName: sym).font(.system(size: 9 * s)).foregroundColor(c)
            Text(v).font(.system(size: 8 * s, weight: .bold))
        }
    }
}

// MARK: - Правое меню
private struct SideMenu: View {
    @Binding var selected: DealsTab
    let s: CGFloat

    private var items: [DealsTab] {
        switch selected {
        case .mythicForge, .purchaseGift, .prizePath, .materialsPack, .growthPack, .amazingRebate, .ucPurchase:
            return [.mythicForge, .purchaseGift, .prizePath, .materialsPack, .growthPack, .amazingRebate, .ucPurchase]
        case .groupPurchase:
            return [.groupPurchase, .mythicForge, .purchaseGift, .prizePath, .materialsPack, .growthPack, .amazingRebate]
        default:
            return [.materialsPack, .growthPack, .amazingRebate, .ucPurchase, .subscription, .hotEvents, .purchaseWOW]
        }
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            // тонкая вертикальная линия
            Rectangle().fill(Color.black.opacity(0.15))
                .frame(width: 1 * s, height: 340 * s)
                .position(x: 718 * s, y: 190 * s)

            ForEach(Array(items.enumerated()), id: \.element.id) { idx, t in
                let y = (59 + CGFloat(idx) * 44.5) * s
                Button { withAnimation(.easeInOut(duration: 0.2)) { selected = t } } label: {
                    ZStack {
                        if t == selected {
                            Rectangle().fill(Color.dealsNavy)
                                .overlay(alignment: .leading) {
                                    Rectangle().fill(Color.dealsAccent).frame(width: 3 * s)
                                }
                                .frame(width: 95 * s, height: 36 * s)
                        }
                        Text(t.rawValue)
                            .font(.system(size: 9.5 * s, weight: .semibold))
                            .foregroundColor(t == selected ? .white : .dealsText)
                            .multilineTextAlignment(.center)
                            .frame(width: 90 * s)
                        if t.isNew {
                            Text("NEW")
                                .font(.system(size: 4 * s, weight: .heavy))
                                .padding(.horizontal, 3 * s).padding(.vertical, 1 * s)
                                .background(Color.dealsRed)
                                .foregroundColor(.white)
                                .clipShape(Capsule())
                                .offset(x: 18 * s, y: -20 * s)
                        }
                    }
                }
                .buttonStyle(.plain)
                .position(x: 770 * s, y: y)
            }
        }
    }
}

private struct EventShopButton: View {
    let s: CGFloat
    var body: some View {
        HStack(spacing: 3 * s) {
            Image(systemName: "tag.fill").font(.system(size: 8 * s)).foregroundColor(.purple)
            Text("Event Shop").font(.system(size: 9 * s, weight: .bold))
            Image(systemName: "chevron.right").font(.system(size: 7 * s, weight: .bold))
        }
        .foregroundColor(.dealsText)
        .frame(width: 90 * s, height: 20 * s)
        .background(Color.white)
        .overlay(Rectangle().stroke(Color.black.opacity(0.25), lineWidth: 0.5))
        .position(x: 770 * s, y: 358 * s)
    }
}

// MARK: - UC Purchase
private struct UCPurchasePage: View {
    let s: CGFloat
    private let xs: [CGFloat] = [293, 421, 550]
    private let ys: [CGFloat] = [43, 200]

    var body: some View {
        ZStack(alignment: .topLeading) {
            // персонаж (замените на ваш ассет "character")
            characterPlaceholder
            purchaseBonus

            ForEach(0..<6, id: \.self) { i in
                UCCard(pack: ucPacks[i], s: s)
                    .frame(width: 120 * s, height: 147 * s)
                    .position(x: (xs[i % 3] + 60) * s, y: (ys[i / 3] + 73.5) * s)
            }
        }
    }

    private var characterPlaceholder: some View {
        Image("character")    // ← положите сюда арт персонажа
            .resizable().scaledToFit()
            .frame(width: 250 * s, height: 330 * s)
            .position(x: 150 * s, y: 190 * s)
    }

    private var purchaseBonus: some View {
        ZStack(alignment: .topLeading) {
            Text("PURCHASE BONUS")
                .font(.system(size: 26 * s, weight: .black, design: .rounded))
                .italic()
                .foregroundStyle(LinearGradient(colors: [.orange, Color(red: 1, green: 0.6, blue: 0.1)],
                                                startPoint: .top, endPoint: .bottom))
                .position(x: 184 * s, y: 236 * s)
            Text("Available after purchasing UC")
                .font(.system(size: 8.5 * s, weight: .bold))
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.6), radius: 1)
                .position(x: 168 * s, y: 262 * s)

            let rewards: [(String, String, String, Color)] = [
                ("60 UC", "Collect", "clock", Color(red: 0.1, green: 0.5, blue: 0.3)),
                ("120 UC", "Collect", "icloud.and.arrow.down", Color(red: 0.2, green: 0.15, blue: 0.3)),
                ("Any UC amount", "1000 → 180", "icloud.and.arrow.down", Color(red: 0.25, green: 0.15, blue: 0.35)),
            ]
            ForEach(0..<3, id: \.self) { i in
                let r = rewards[i]
                VStack(spacing: 0) {
                    ZStack {
                        r.3
                        Image(systemName: r.2).foregroundColor(.white.opacity(0.9)).font(.system(size: 14 * s))
                    }
                    .frame(height: 52 * s)
                    .overlay(alignment: .topLeading) {
                        if i < 2 {
                            Text("FREE").font(.system(size: 5 * s, weight: .heavy))
                                .padding(.horizontal, 2 * s)
                                .background(Color.green).foregroundColor(.white)
                        }
                    }
                    Text(r.1)
                        .font(.system(size: 7.5 * s, weight: .heavy))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity).frame(height: 14 * s)
                        .background(Color(red: 0.55, green: 0.40, blue: 0.10))
                    Text(r.0).font(.system(size: 5.5 * s)).foregroundColor(.white.opacity(0.8))
                }
                .frame(width: 52 * s)
                .position(x: (125 + CGFloat(i) * 60) * s, y: 308 * s)
            }
            Text("Subscription fee is not included.")
                .font(.system(size: 5 * s)).foregroundColor(.white.opacity(0.85))
                .position(x: 168 * s, y: 372 * s)
        }
    }
}

private struct UCCard: View {
    let pack: UCPack
    let s: CGFloat

    var body: some View {
        VStack(spacing: 0) {
            if let r = pack.ribbon {
                HStack(spacing: 2 * s) {
                    Text(r).font(.system(size: 9.5 * s, weight: .heavy))
                    Text("Return Exclusive").font(.system(size: 5 * s, weight: .bold))
                    Image(systemName: "chevron.right").font(.system(size: 6 * s, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity).frame(height: 19 * s)
                .background(Color.dealsOrange)
            }
            ZStack {
                Color.dealsCard
                Image(systemName: pack.symbol)
                    .resizable().scaledToFit()
                    .foregroundStyle(LinearGradient(colors: [Color(red: 1, green: 0.85, blue: 0.4),
                                                             Color(red: 0.7, green: 0.5, blue: 0.1)],
                                                    startPoint: .top, endPoint: .bottom))
                    .frame(width: 68 * s, height: 55 * s)
                    .offset(y: pack.ribbon == nil ? -4 * s : 0)
            }
            HStack(spacing: 2 * s) {
                Image(systemName: "circle.hexagongrid.fill").font(.system(size: 7 * s))
                Text(pack.ucText).font(.system(size: 9 * s, weight: .semibold))
                if let b = pack.bonus {
                    Image(systemName: "circle.hexagongrid.fill").font(.system(size: 7 * s)).foregroundColor(.white)
                    Text(b).font(.system(size: 9 * s, weight: .semibold))
                        .foregroundColor(pack.ucText == "60" ? .white : Color(red: 1, green: 0.8, blue: 0.2))
                }
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity).frame(height: 18 * s)
            .background(Color.dealsCard)

            Text(pack.price)
                .font(.system(size: 14 * s, weight: .heavy))
                .foregroundColor(.black)
                .frame(maxWidth: .infinity).frame(height: 26 * s)
                .background(LinearGradient(colors: [Color(red: 1, green: 0.78, blue: 0.2), Color.dealsYellow],
                                           startPoint: .top, endPoint: .bottom))
        }
        .overlay(alignment: .top) {
            if pack.ribbon == nil { Rectangle().fill(Color.dealsAccent).frame(height: 1.5 * s) }
        }
    }
}

// MARK: - Materials Pack
private struct MaterialsPackPage: View {
    let s: CGFloat
    private let frames: [(x: CGFloat, w: CGFloat)] = [(63, 182), (250, 183), (438, 183), (627, 80)]

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(Array(materialPanels.enumerated()), id: \.element.id) { i, p in
                MaterialPanelView(panel: p, s: s)
                    .frame(width: frames[i].w * s, height: 297 * s)
                    .position(x: (frames[i].x + frames[i].w / 2) * s, y: (50 + 148.5) * s)
            }
            // нижние подписи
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
        .mask(
            Rectangle().frame(width: 708 * s, height: refH * s)
                .position(x: 354 * s, y: refH * s / 2)
        )
    }
}

private struct MaterialPanelView: View {
    let panel: MaterialPanel
    let s: CGFloat

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(colors: panel.colors, startPoint: .top, endPoint: .bottom)
            Rectangle().stroke(Color.white.opacity(0.35), lineWidth: 1)

            VStack(spacing: 4 * s) {
                Text(panel.title)
                    .font(.system(size: 11.5 * s, weight: .bold))
                    .foregroundColor(.white)
                    .shadow(color: .black, radius: 2)
                HStack(spacing: 4 * s) {
                    ForEach(0..<panel.items.count, id: \.self) { i in
                        MaterialItem(item: panel.items[i], s: s)
                    }
                }
                .padding(.horizontal, 4 * s)
            }
            .padding(.bottom, 4 * s)
        }
    }
}

private struct MaterialItem: View {
    let item: (discount: String, sub: String, old: String?, price: String)
    let s: CGFloat

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .topLeading) {
                LinearGradient(colors: [Color(red: 0.25, green: 0.15, blue: 0.45), Color(red: 0.15, green: 0.10, blue: 0.30)],
                               startPoint: .top, endPoint: .bottom)
                Text(item.discount)
                    .font(.system(size: 5.5 * s, weight: .heavy))
                    .foregroundColor(.white)
                    .padding(.horizontal, 2 * s)
                    .background(Color.dealsRed)
                Image(systemName: "shippingbox.fill")
                    .font(.system(size: 26 * s))
                    .foregroundColor(.orange.opacity(0.9))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                Image(systemName: "bell").font(.system(size: 5 * s)).foregroundColor(.white.opacity(0.6))
                    .frame(maxWidth: .infinity, alignment: .trailing).padding(2 * s)
            }
            .frame(height: 62 * s)
            Text(item.sub)
                .font(.system(size: 5.5 * s, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity).frame(height: 10 * s)
                .background(Color.black.opacity(0.35))
            HStack(spacing: 2 * s) {
                if let o = item.old {
                    Text(o).strikethrough().font(.system(size: 7 * s, weight: .bold)).foregroundColor(.dealsRed)
                    Image(systemName: "circle.hexagongrid.fill").font(.system(size: 6 * s))
                }
                Text(item.price).font(.system(size: 8 * s, weight: .heavy))
            }
            .foregroundColor(.dealsText)
            .frame(maxWidth: .infinity).frame(height: 16 * s)
            .background(Color(white: 0.92))
        }
    }
}

// MARK: - Subscription
private struct SubscriptionPage: View {
    let s: CGFloat
    var body: some View {
        ZStack(alignment: .topLeading) {
            Text("Subscribe to both Prime and Prime Plus for more benefits.")
                .font(.system(size: 6 * s)).foregroundColor(.dealsText)
                .position(x: 150 * s, y: 12 * s)
            card(x: 67, title: "PRIME", mult: "×12.5", valueText: "Value 750", price: "US$0.99/mo",
                 accent: Color(red: 0.2, green: 0.75, blue: 0.85))
            card(x: 285, title: "PRIME PLUS", mult: "×15", valueText: "Value 9000", price: "US$9.99/mo",
                 accent: Color(red: 1, green: 0.8, blue: 0.2))
            Text("Go to Cyber Subscription")
                .font(.system(size: 9 * s, weight: .bold))
                .foregroundColor(.black)
                .frame(width: 150 * s, height: 26 * s)
                .background(Color(red: 0.6, green: 0.95, blue: 0.2))
                .position(x: 142 * s, y: 349 * s)
        }
    }

    private func card(x: CGFloat, title: String, mult: String, valueText: String, price: String, accent: Color) -> some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "crown.fill").foregroundColor(.white)
                Text(title).font(.system(size: 14 * s, weight: .heavy)).foregroundColor(.white)
                Spacer()
                VStack(alignment: .trailing, spacing: 0) {
                    Text(mult).font(.system(size: 20 * s, weight: .black)).foregroundColor(.black)
                    Text(valueText).font(.system(size: 6 * s, weight: .bold))
                }
            }
            .padding(.horizontal, 8 * s)
            .frame(height: 48 * s)
            .background(LinearGradient(colors: [Color.dealsNavy, accent], startPoint: .leading, endPoint: .trailing))

            VStack(alignment: .leading, spacing: 6 * s) {
                Text("Subscribe to Immediately Get").font(.system(size: 7 * s, weight: .bold))
                HStack(spacing: 14 * s) {
                    Image(systemName: "circle.hexagongrid.fill").font(.system(size: 22 * s)).foregroundColor(.dealsText)
                    Image(systemName: "bitcoinsign.circle.fill").font(.system(size: 22 * s)).foregroundColor(.orange)
                }
                Text("Subscription Perks").font(.system(size: 7 * s, weight: .bold))
                Text("Claimable Daily").font(.system(size: 7 * s, weight: .bold))
                Spacer(minLength: 0)
                Text(price).font(.system(size: 9 * s, weight: .heavy))
                    .frame(maxWidth: .infinity).frame(height: 22 * s)
                    .background(Color.dealsYellow)
            }
            .padding(8 * s)
            .foregroundColor(.dealsText)
            .background(Color.white)
        }
        .frame(width: 200 * s, height: 250 * s)
        .position(x: (x + 100) * s, y: 160 * s)
    }
}

// MARK: - Purchase Gift
private struct PurchaseGiftPage: View {
    let s: CGFloat
    var body: some View {
        ZStack(alignment: .topLeading) {
            Text("SUPERIOR PURCHASE GIFT")
                .font(.system(size: 26 * s, weight: .black))
                .foregroundColor(.dealsText)
                .position(x: 190 * s, y: 30 * s)
            Text("2026/11/13 - 2026/11/30 (UTC+0)")
                .font(.system(size: 6.5 * s)).foregroundColor(.dealsText)
                .position(x: 90 * s, y: 55 * s)
            Text("Total UC Purchased").font(.system(size: 11 * s, weight: .bold))
                .foregroundColor(.dealsText).position(x: 80 * s, y: 85 * s)
            HStack(spacing: 0) {
                Text("0").foregroundColor(.dealsOrange)
                Text("/36000").foregroundColor(.dealsText)
            }
            .font(.system(size: 22 * s, weight: .heavy))
            .position(x: 70 * s, y: 108 * s)

            Rectangle().fill(Color.black.opacity(0.4)).frame(width: 540 * s, height: 1 * s)
                .position(x: 330 * s, y: 148 * s)
            ForEach(Array([0, 60, 180, 300].enumerated()), id: \.offset) { i, v in
                Text("\(v)").font(.system(size: 6 * s)).foregroundColor(.dealsText)
                    .position(x: (62 + CGFloat(i) * 120) * s, y: 138 * s)
            }
            ForEach(0..<4, id: \.self) { i in
                RoundedRectangle(cornerRadius: 0)
                    .fill(Color.dealsCard)
                    .overlay(Image(systemName: "gift.fill").font(.system(size: 22 * s)).foregroundColor(.red))
                    .frame(width: 98 * s, height: 98 * s)
                    .position(x: (115 + CGFloat(i) * 130) * s, y: 230 * s)
            }
            Text("Collect All")
                .font(.system(size: 9 * s, weight: .bold))
                .foregroundColor(.white.opacity(0.7))
                .frame(width: 100 * s, height: 22 * s)
                .background(Color.gray.opacity(0.5))
                .position(x: 480 * s, y: 354 * s)
        }
    }
}

// MARK: - Информационные страницы (Mythic Forge / Group Purchase / Prize Path)
private struct InfoPage: View {
    let title: String
    let text: String
    let size: String
    let s: CGFloat

    var body: some View {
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
            .background(Color.dealsYellow)
            .position(x: 645 * s, y: 345 * s)
        }
    }
}

#Preview(traits: .landscapeLeft) {
    DealsShopView()
}
