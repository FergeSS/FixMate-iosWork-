import SwiftUI

struct RootView: View {
    @EnvironmentObject private var settings: AppSettings
    @State private var started = false

    var body: some View {
        ZStack {
            if started { MainTabs(onHome: { started = false }).transition(.move(edge: .trailing)) }
            else { StartView { withAnimation(.easeInOut(duration: 0.28)) { started = true } }.transition(.move(edge: .leading)) }
        }
    }
}

struct StartView: View {
    @EnvironmentObject private var settings: AppSettings
    let action: () -> Void
    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .bottom) {
                Image("startScreen").resizable().scaledToFill()
                    .frame(width: proxy.size.width, height: proxy.size.height).clipped().ignoresSafeArea()
                Button(action: action) {
                    ZStack {
                        Image("main button").resizable()
                        Text(settings.text("Get Started")).font(.jost(28, medium: true)).tracking(-0.65).foregroundStyle(.white).offset(x: 5)
                    }
                    .frame(height: 60)
                }
                .buttonStyle(.plain).frame(width: 350).padding(.bottom, 40)
            }
        }
        .ignoresSafeArea()
        .onAppear { UIApplication.shared.statusBarStyle = .lightContent }
        .onDisappear { UIApplication.shared.statusBarStyle = .darkContent }
    }
}

struct MainTabs: View {
    @EnvironmentObject private var settings: AppSettings
    @State private var tab = 0
    let onHome: () -> Void
    private let titles = ["Devices Accounting", "Finance Accounting", "Home appliances", "Recommendations", "Settings"]

    var body: some View {
        VStack(spacing: 0) {
            Header(title: settings.text(titles[tab]), home: onHome)
            ZStack {
                switch tab {
                case 0: DevicesView()
                case 1: FinanceView()
                case 2: TechView()
                case 3: ArticlesView()
                default: SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            CustomTabs(selection: $tab)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
}

struct Header: View {
    let title: String
    let home: () -> Void
    var body: some View {
        ZStack {
            Text(title).font(.jost(24)).foregroundStyle(Theme.ink)
            HStack { Button(action: home) { Image("home").resizable().scaledToFit().frame(width: 30, height: 30) }.buttonStyle(.plain); Spacer() }
        }
        .padding(.horizontal, 20).frame(height: 54).background(Color.white)
    }
}

struct GradientBackground: View {
    var body: some View { LinearGradient(colors: [.white, Theme.pale], startPoint: .top, endPoint: .bottom).ignoresSafeArea() }
}

struct CustomTabs: View {
    @Binding var selection: Int
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<5, id: \.self) { index in
                Button { selection = index } label: {
                    Image("icon\(index + 1) \(selection == index ? "active" : "inactive")")
                        .resizable().scaledToFit().frame(width: 42, height: 42).offset(y: -8)
                }.frame(maxWidth: .infinity).buttonStyle(.plain)
            }
        }
        .frame(height: 56).background(Color.white.shadow(color: .black.opacity(0.15), radius: 2, y: -1))
    }
}

struct PrimaryButton: View {
    let title: String
    let action: () -> Void
    var body: some View {
        Button(action: action) { Text(title).font(.jost(18, medium: true)).foregroundStyle(.white).frame(maxWidth: .infinity, minHeight: 60).background(Theme.blue).clipShape(RoundedRectangle(cornerRadius: 8)) }
        .buttonStyle(.plain)
    }
}

struct FormButton: View {
    let title: String; let action: () -> Void
    var body: some View {
        Button(action: action) { Text(title).font(.jost(16, medium: true)).foregroundStyle(Theme.ink).frame(maxWidth: .infinity, minHeight: 60).background(Color.white).overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.blue)) }
        .buttonStyle(.plain)
    }
}

struct FramedField: View {
    let placeholder: String; @Binding var text: String; var icon: String? = nil; var keyboard: UIKeyboardType = .default
    var body: some View {
        HStack(spacing: 8) {
            if let icon { Image(icon).resizable().scaledToFit().frame(width: 24, height: 24) }
            TextField(placeholder, text: $text).font(.jost(16)).keyboardType(keyboard)
        }.padding(.horizontal, 12).frame(height: 50).background(Color.white).overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.border))
    }
}
