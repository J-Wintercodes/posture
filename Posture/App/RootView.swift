import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            if app.settings.value.onboardingDone {
                MainShell()
                    .transition(.opacity)
            } else {
                OnboardingFlow()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: app.settings.value.onboardingDone)
    }
}

enum AppTab: String, CaseIterable, Identifiable {
    case home, routines, insights, tracker

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: return "Home"
        case .routines: return "Routines"
        case .insights: return "Insights"
        case .tracker: return "Journal"
        }
    }

    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .routines: return "figure.flexibility"
        case .insights: return "chart.xyaxis.line"
        case .tracker: return "calendar"
        }
    }
}

struct MainShell: View {
    @Environment(AppModel.self) private var app
    @Environment(\.scenePhase) private var scenePhase
    @State private var tab: AppTab = .home
    @State private var showEvening = false
    /// A pain question waiting for the evening screen to finish closing; a
    /// sheet cannot open while the full-screen cover is still up.
    @State private var pendingPain: PainPrompt?
    /// The evening whose screen was already shown, so it comes once a night.
    @AppStorage("eveningShownKey") private var eveningShownKey = ""

    /// From 22:00 until 4 a.m. (when `DayKey.eveningDay` turns over).
    static func isEveningHour(_ date: Date, calendar: Calendar = .current) -> Bool {
        let hour = calendar.component(.hour, from: date)
        return hour >= 22 || hour < 4
    }

    /// From 22:00 the first time the app opens, once per evening, when
    /// nothing else covers the screen and the question is still open.
    private func maybeShowEvening() {
        let now = Date()
        guard Self.isEveningHour(now), app.settings.value.painCheckEnabled else { return }
        let key = app.tonightKey
        guard eveningShownKey != key,
              app.log.painLevel(on: DayKey.eveningDay(for: now)) == nil,
              !app.showLive, app.painPrompt == nil, app.activeRoutine == nil,
              !app.showProfile, !app.showCalibration
        else { return }
        eveningShownKey = key
        showEvening = true
    }

    var body: some View {
        @Bindable var app = app
        ZStack(alignment: .bottom) {
            Group {
                switch tab {
                case .home: HomeView()
                case .routines: RoutinesView()
                case .insights: InsightsView()
                case .tracker: TrackerView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            FloatingTabBar(selection: $tab)
                .padding(.bottom, 4)
        }
        .fullScreenCover(isPresented: $app.showLive) {
            LiveSessionView()
                .environment(app)
                .preferredColorScheme(.dark)
        }
        .fullScreenCover(isPresented: $showEvening, onDismiss: {
            // Only once the cover is gone can the pain sheet open reliably.
            guard let prompt = pendingPain else { return }
            pendingPain = nil
            if app.painPrompt == nil { app.painPrompt = prompt }
        }) {
            EveningView(
                onPain: {
                    pendingPain = PainPrompt(dayKey: app.tonightKey)
                    showEvening = false
                },
                onClose: { showEvening = false }
            )
            .preferredColorScheme(.dark)
        }
        .onAppear { maybeShowEvening() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { maybeShowEvening() }
        }
        .onChange(of: app.painPrompt != nil) { _, asked in
            // A tapped bedtime notification can land just after the evening
            // screen opened. Close the screen and ask once it is gone.
            guard asked, showEvening, let prompt = app.painPrompt else { return }
            app.painPrompt = nil
            pendingPain = prompt
            showEvening = false
        }
        .sheet(item: shellRoutine) { routine in
            RoutinePlayerView(routine: routine)
                .environment(app)
                .preferredColorScheme(.dark)
        }
        .sheet(item: $app.painPrompt) { prompt in
            PainCheckSheet(prompt: prompt)
                .environment(app)
                .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $app.showProfile, onDismiss: { app.settingsChanged() }) {
            ProfileSheet()
                .environment(app)
                .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $app.showCalibration) {
            CalibrationView(onDone: { app.showCalibration = false })
                .environment(app)
                .preferredColorScheme(.dark)
        }
    }
}

extension MainShell {
    /// The live screen covers this one and shows routines itself, so while
    /// it is up the sheet here stays closed.
    fileprivate var shellRoutine: Binding<Routine?> {
        Binding(
            get: { app.showLive ? nil : app.activeRoutine },
            set: { app.activeRoutine = $0 }
        )
    }
}

struct FloatingTabBar: View {
    @Binding var selection: AppTab

    var body: some View {
        HStack(spacing: 4) {
            ForEach(AppTab.allCases) { tab in
                let isSelected = tab == selection
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { selection = tab }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 17, weight: .semibold))
                        Text(tab.title)
                            .font(.ui(10, .medium))
                    }
                    .foregroundStyle(isSelected ? Theme.text : Theme.textFaint)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background {
                        if isSelected {
                            Capsule().fill(Color.white.opacity(0.08))
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
            }
        }
        .padding(6)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().strokeBorder(Theme.stroke, lineWidth: 1))
        .shadow(color: .black.opacity(0.5), radius: 18, y: 8)
        .padding(.horizontal, 26)
    }
}
