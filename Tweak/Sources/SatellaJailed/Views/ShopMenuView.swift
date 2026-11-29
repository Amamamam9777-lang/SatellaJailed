import SwiftUI

@available(iOS 15, *)
private enum ShopSection: String, CaseIterable, Identifiable {
    case materials = "Materials Pack", growth = "Growth Pack", rebate = "Amazing Rebate"
    case uc = "UC Purchase", subscription = "Subscription", events = "Hot Events"
    case wow = "Purchase WOW Tokens", group = "Group Purchase", forge = "Mythic Forge"
    case gift = "Purchase Gift", path = "Prize Path", eventShop = "Event Shop"
    var id: String { rawValue }
}

@available(iOS 15, *)
struct ShopMenuView: View {
    @Binding var isShowing: Bool
    @State private var selected: ShopSection = .uc
    @State private var priceInfo: String?
    private let gold = Color(red: 1, green: 0.72, blue: 0.16)
    private let ink = Color(red: 0.20, green: 0.18, blue: 0.15)
    private let products: [(String,String,String)] = [
        ("60 UC", "", "$0.99"), ("300 UC", "+25", "$4.99"), ("600 UC", "", "$9.99"),
        ("1,500 UC", "+300", "$24.99"), ("3,000 UC", "+850", "$49.99"), ("6,000 UC", "+2,000", "$99.99")
    ]

    var body: some View {
        GeometryReader { geo in
            ZStack {
                background
                VStack(spacing: 0) {
                    header
                    HStack(spacing: 7) {
                        content.frame(maxWidth: .infinity, maxHeight: .infinity)
                        sidebar.frame(width: min(142, geo.size.width * 0.22))
                    }.padding(.horizontal, 8).padding(.bottom, 8)
                }
                if let info = priceInfo { priceOverlay(info).zIndex(4) }
            }.frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea()
        .statusBarHidden(true)
    }

    private var background: some View {
        ZStack {
            LinearGradient(colors: [Color(red:0.76,green:0.73,blue:0.65), Color(red:0.91,green:0.88,blue:0.80), Color(red:0.67,green:0.64,blue:0.57)], startPoint: .topLeading, endPoint: .bottomTrailing)
            RadialGradient(colors: [.white.opacity(0.32), .clear], center: .center, startRadius: 10, endRadius: 450)
        }.ignoresSafeArea()
    }

    private var header: some View {
        HStack(spacing: 8) {
            Image(systemName: "person.crop.circle.fill").font(.system(size: 23)).foregroundColor(ink)
            VStack(alignment: .leading, spacing: 1) {
                Text("SPECIAL OFFERS").font(.system(size: 10, weight: .black, design: .serif)).tracking(1).foregroundColor(ink)
                Text("LIMITED TIME STORE").font(.system(size: 6, weight: .bold)).tracking(1.1).foregroundColor(ink.opacity(0.6))
            }
            Spacer()
            Text("◈  Deals").font(.system(size: 10, weight: .bold)).foregroundColor(ink)
            Button { isShowing = false } label: {
                Image(systemName: "xmark").font(.system(size: 12, weight: .black)).foregroundColor(ink).frame(width: 27,height: 27).background(.white.opacity(0.3), in: Circle())
            }.buttonStyle(.plain)
        }.padding(.horizontal, 10).frame(height: 39)
    }

    private var sidebar: some View {
        VStack(spacing: 2) {
            ForEach(ShopSection.allCases) { item in
                Button { withAnimation(.easeInOut(duration: 0.16)) { selected = item } } label: {
                    Text(item.rawValue).font(.system(size: 8, weight: selected == item ? .black : .semibold, design: .serif))
                        .lineLimit(2).minimumScaleFactor(0.7).multilineTextAlignment(.center)
                        .foregroundColor(selected == item ? .white : ink)
                        .frame(maxWidth: .infinity, minHeight: 25)
                        .background(selected == item ? Color(red:0.12,green:0.20,blue:0.33) : Color.white.opacity(0.22))
                        .overlay(Rectangle().stroke(ink.opacity(0.15), lineWidth: 0.5))
                }.buttonStyle(.plain)
            }
            Spacer(minLength: 0)
            Text("Event Shop  ›").font(.system(size: 8, weight: .black, design: .serif)).foregroundColor(ink).frame(maxWidth: .infinity,minHeight: 23).background(gold)
        }.padding(5).background(ink.opacity(0.08)).overlay(Rectangle().stroke(.white.opacity(0.45),lineWidth:1))
    }

    @ViewBuilder private var content: some View {
        switch selected {
        case .uc: ucContent
        case .subscription: subscriptionContent
        case .materials: featureContent("MATERIALS PACK", "Upgrade your equipment", ["Upgradable Firearm Materials", "X-Suit Materials", "Mythic Emblem"], ["shippingbox.fill", "sparkles", "seal.fill"])
        case .growth: featureContent("GROWTH PACK", "Special growth rewards", ["Growth Pack", "Level Rewards"], ["chart.line.uptrend.xyaxis", "star.fill"])
        case .rebate: featureContent("PURCHASE BONUS", "Available limited-time rewards", ["First Purchase Bonus", "Daily Rebate"], ["gift.fill", "percent"])
        case .events: featureContent("HOT EVENTS", "Explore current events", ["Featured Event", "Event Rewards"], ["flame.fill", "gift.fill"])
        case .wow: featureContent("WOW TOKENS", "Token bundles", ["WOW Token Pack"], ["ticket.fill"])
        case .group: featureContent("GROUP PURCHASE", "Group offer overview", ["Group Offer"], ["person.2.fill"])
        case .forge: featureContent("MYTHIC FORGE", "Forge event overview", ["Mythic Forge"], ["flame.fill"])
        case .gift: featureContent("PURCHASE GIFT", "Gift section preview", ["Gift Bundle"], ["gift.fill"])
        case .path: featureContent("PRIZE PATH", "Prize path overview", ["Prize Path"], ["map.fill"])
        case .eventShop: featureContent("EVENT SHOP", "Event items preview", ["Event Items"], ["bag.fill"])
        }
    }

    private var ucContent: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text("PURCHASE BONUS").font(.system(size: 13, weight: .black, design: .serif)).foregroundColor(ink)
                Spacer(); Text("Available limited-time rewards").font(.system(size: 7, weight: .semibold, design: .serif)).foregroundColor(ink.opacity(0.65))
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: 3), spacing: 5) {
                ForEach(products.indices, id: \.self) { i in
                    VStack(spacing: 2) {
                        HStack { Text(products[i].1.isEmpty ? "UC" : "BONUS \(products[i].1)"); Spacer(); Image(systemName: "diamond.fill") }
                            .font(.system(size: 6, weight: .black)).foregroundColor(.white).padding(.horizontal, 5).frame(height: 13)
                            .background(Color(red:0.15,green:0.21,blue:0.29))
                        ZStack {
                            LinearGradient(colors: [Color(red:0.86,green:0.83,blue:0.76),Color(red:0.66,green:0.63,blue:0.56)], startPoint: .topLeading,endPoint: .bottomTrailing)
                            VStack(spacing: 2) {
                                Image(systemName: "diamond.fill").font(.system(size: 24)).foregroundColor(Color(red:0.65,green:0.49,blue:0.24)).shadow(color:.black.opacity(0.2),radius:2,y:2)
                                Text(products[i].0).font(.system(size: 9,weight:.black,design:.serif)).foregroundColor(ink)
                            }
                        }
                        .frame(maxHeight: .infinity)
                        Button { priceInfo = "\(products[i].0)  •  \(products[i].2)" } label: {
                            Text(products[i].2).font(.system(size:10,weight:.black,design:.serif)).foregroundColor(ink).frame(maxWidth:.infinity,minHeight:21).background(LinearGradient(colors:[Color(red:1,green:0.83,blue:0.4),gold],startPoint:.top,endPoint:.bottom))
                        }.buttonStyle(.plain)
                    }.frame(minHeight: 84).background(.white.opacity(0.2)).overlay(Rectangle().stroke(ink.opacity(0.24),lineWidth:0.7))
                }
            }
        }.padding(7).background(.white.opacity(0.23)).overlay(Rectangle().stroke(.white.opacity(0.55),lineWidth:1))
    }

    private var subscriptionContent: some View {
        HStack(spacing: 7) {
            subscriptionCard("PRIME", "60 UC", "150 UC", "$0.99/mo")
            subscriptionCard("PRIME PLUS", "660 UC", "1,440 UC", "$9.99/mo")
        }.padding(7).background(.white.opacity(0.25))
    }

    private func subscriptionCard(_ name:String,_ base:String,_ extra:String,_ price:String) -> some View {
        VStack(spacing:7) {
            HStack { Image(systemName:"crown.fill"); Text(name).font(.system(size:13,weight:.black,design:.serif)); Spacer(); Text("×15") }.foregroundColor(.white).padding(7).background(Color(red:0.13,green:0.31,blue:0.29))
            Text("Subscribe to immediately get").font(.system(size:7,weight:.semibold)).foregroundColor(ink)
            HStack { Text(base); Spacer(); Text(extra) }.font(.system(size:10,weight:.black,design:.serif)).foregroundColor(ink)
            Spacer()
            Text("Subscription Perks  •  Claimable Daily").font(.system(size:7,weight:.bold)).foregroundColor(ink)
            Text(price).font(.system(size:10,weight:.black,design:.serif)).foregroundColor(ink).frame(maxWidth:.infinity,minHeight:23).background(gold)
        }.padding(6).frame(maxWidth:.infinity,maxHeight:.infinity).background(.white.opacity(0.5)).overlay(Rectangle().stroke(ink.opacity(0.28),lineWidth:1))
    }

    private func featureContent(_ title:String,_ subtitle:String,_ names:[String],_ symbols:[String]) -> some View {
        VStack(alignment:.leading,spacing:7) {
            Text(title).font(.system(size:13,weight:.black,design:.serif)).foregroundColor(ink)
            Text(subtitle).font(.system(size:8,weight:.semibold,design:.serif)).foregroundColor(ink.opacity(0.65))
            HStack(spacing:7) {
                ForEach(names.indices,id:\.self) { i in
                    VStack(spacing:5) {
                        ZStack {
                            LinearGradient(colors:[Color(red:0.25,green:0.34,blue:0.38),Color(red:0.10,green:0.17,blue:0.22)],startPoint:.topLeading,endPoint:.bottomTrailing)
                            Image(systemName:symbols[i]).font(.system(size:30,weight:.light)).foregroundColor(gold)
                        }.frame(maxWidth:.infinity,maxHeight:.infinity)
                        Text(names[i]).font(.system(size:8,weight:.black,design:.serif)).foregroundColor(ink).lineLimit(2).multilineTextAlignment(.center)
                    }.padding(5).frame(maxWidth:.infinity,maxHeight:.infinity).background(.white.opacity(0.35)).overlay(Rectangle().stroke(ink.opacity(0.24),lineWidth:0.8))
                }
            }
        }.padding(8).background(.white.opacity(0.22)).overlay(Rectangle().stroke(.white.opacity(0.5),lineWidth:1))
    }

    private func priceOverlay(_ info:String) -> some View {
        ZStack {
            Color.black.opacity(0.48).ignoresSafeArea()
            VStack(spacing:9) {
                HStack { Text("ITEM DETAILS").font(.system(size:10,weight:.black,design:.serif)).tracking(1); Spacer(); Button { priceInfo=nil } label: { Image(systemName:"xmark") } }
                Text(info).font(.system(size:17,weight:.black,design:.serif))
                Text("Visual preview only. No payment or purchase is processed.").font(.system(size:8,weight:.medium)).multilineTextAlignment(.center).foregroundColor(.white.opacity(0.72))
                Button("Close") { priceInfo=nil }.font(.system(size:10,weight:.black)).foregroundColor(ink).padding(.horizontal,30).padding(.vertical,7).background(gold)
            }.foregroundColor(.white).padding(15).frame(maxWidth:270).background(Color(red:0.13,green:0.14,blue:0.15)).overlay(Rectangle().stroke(gold.opacity(0.8),lineWidth:1))
        }
    }
}
