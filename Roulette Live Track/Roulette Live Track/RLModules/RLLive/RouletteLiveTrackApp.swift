import SwiftUI
import Foundation
import Combine

// MARK: - Models

enum RouletteWheelType: String, CaseIterable, Codable, Identifiable {
    case european
    case american
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .european:
            return "European 0"
        case .american:
            return "American 0/00"
        }
    }
}

enum RouletteNumberColor: String, Codable {
    case red
    case black
    case green
    
    static func color(for number: Int) -> RouletteNumberColor {
        if number == 0 || number == -1 {
            return .green
        }
        
        return number % 2 == 1 ? .red : .black
    }
    
    var swiftUIColor: Color {
        switch self {
        case .red:
            return Color(red: 0.72, green: 0.02, blue: 0.02)
        case .black:
            return Color(red: 0.02, green: 0.02, blue: 0.02)
        case .green:
            return Color(red: 0.0, green: 0.55, blue: 0.15)
        }
    }
}

enum BetCategory: String, Codable, CaseIterable, Identifiable {
    case outside
    case dozensColumns
    case cornersSplits
    case straight
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .outside:
            return "Outside Bets"
        case .dozensColumns:
            return "Dozens / Columns"
        case .cornersSplits:
            return "Corners / Splits"
        case .straight:
            return "Straight Numbers"
        }
    }
}

enum BetType: String, Codable, CaseIterable, Identifiable {
    case red
    case black
    case even
    case odd
    case low
    case high
    case dozen1
    case dozen2
    case dozen3
    case column1
    case column2
    case column3
    case straight
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .red:
            return "Red"
        case .black:
            return "Black"
        case .even:
            return "Even"
        case .odd:
            return "Odd"
        case .low:
            return "1–18"
        case .high:
            return "19–36"
        case .dozen1:
            return "1st Dozen"
        case .dozen2:
            return "2nd Dozen"
        case .dozen3:
            return "3rd Dozen"
        case .column1:
            return "1st Column"
        case .column2:
            return "2nd Column"
        case .column3:
            return "3rd Column"
        case .straight:
            return "Straight Number"
        }
    }
    
    var category: BetCategory {
        switch self {
        case .red, .black, .even, .odd, .low, .high:
            return .outside
        case .dozen1, .dozen2, .dozen3, .column1, .column2, .column3:
            return .dozensColumns
        case .straight:
            return .straight
        }
    }
    
    var profitMultiplier: Double {
        switch self {
        case .red, .black, .even, .odd, .low, .high:
            return 1
        case .dozen1, .dozen2, .dozen3, .column1, .column2, .column3:
            return 2
        case .straight:
            return 35
        }
    }
    
    func isWin(number: Int, straightNumber: Int?) -> Bool {
        if self == .straight {
            return number == straightNumber
        }
        
        guard number > 0 else {
            return false
        }
        
        switch self {
        case .red:
            return RouletteNumberColor.color(for: number) == .red
        case .black:
            return RouletteNumberColor.color(for: number) == .black
        case .even:
            return number % 2 == 0
        case .odd:
            return number % 2 != 0
        case .low:
            return (1...18).contains(number)
        case .high:
            return (19...36).contains(number)
        case .dozen1:
            return (1...12).contains(number)
        case .dozen2:
            return (13...24).contains(number)
        case .dozen3:
            return (25...36).contains(number)
        case .column1:
            return number % 3 == 1
        case .column2:
            return number % 3 == 2
        case .column3:
            return number % 3 == 0
        case .straight:
            return number == straightNumber
        }
    }
}

struct Spin: Identifiable, Codable {
    let id: UUID
    let date: Date
    let number: Int
    let betAmount: Double
    let betType: BetType
    let straightNumber: Int?
    let delta: Double
    let balanceAfter: Double
    
    var isWin: Bool {
        delta > 0
    }
}

struct Tip: Identifiable, Codable {
    let id: Int
    let icon: String
    let text: String
}

enum RiskLevel: String, Codable {
    case low
    case medium
    case high
    
    var title: String {
        switch self {
        case .low:
            return "Low Risk"
        case .medium:
            return "Medium Risk"
        case .high:
            return "High Risk"
        }
    }
    
    var icon: String {
        switch self {
        case .low:
            return "🟢"
        case .medium:
            return "🟡"
        case .high:
            return "🔴"
        }
    }
    
    var color: Color {
        switch self {
        case .low:
            return .green
        case .medium:
            return .yellow
        case .high:
            return .red
        }
    }
}

struct Strategy: Identifiable, Codable {
    let id: String
    let icon: String
    let name: String
    let type: String
    let description: String
    let risk: RiskLevel
    let checklist: [String]
    
    init(
        icon: String,
        name: String,
        type: String,
        description: String,
        risk: RiskLevel,
        checklist: [String]
    ) {
        self.id = name
        self.icon = icon
        self.name = name
        self.type = type
        self.description = description
        self.risk = risk
        self.checklist = checklist
    }
}

struct ChecklistItem: Identifiable, Codable {
    let id: UUID
    var title: String
    var isDone: Bool
    
    init(id: UUID = UUID(), title: String, isDone: Bool = false) {
        self.id = id
        self.title = title
        self.isDone = isDone
    }
}

struct AppSettings: Codable {
    var playerName: String
    var startBank: Double
    var stopLoss: Double
    var takeProfit: Double
    var maxSessionMinutes: Int
    var currency: String
    var rouletteType: RouletteWheelType
    
    static let defaultSettings = AppSettings(
        playerName: "Guest",
        startBank: 1000,
        stopLoss: 300,
        takeProfit: 500,
        maxSessionMinutes: 60,
        currency: "$",
        rouletteType: .european
    )
}

struct AppSnapshot: Codable {
    var settings: AppSettings
    var currentBalance: Double
    var spins: [Spin]
    var checklistItems: [ChecklistItem]
    var selectedStrategyID: String?
    var sessionStartedAt: Date?
    var sessionEndedAt: Date?
    var isSessionActive: Bool
}

// MARK: - Seed Data

enum SeedData {
    static let tips: [Tip] = [
        Tip(id: 1, icon: "tip1", text: "Do not bet on Zero too often. The chance of hitting it is only 2.7%."),
        Tip(id: 2, icon: "tip2", text: "After 3 losses in a row, stop for 60 seconds. Adrenaline distorts risk perception."),
        Tip(id: 3, icon: "tip3", text: "Doubling your bet does not change the math. Table limits will still stop progression."),
        Tip(id: 4, icon: "tip1", text: "Bet only 1–2% of your bankroll on a single spin."),
        Tip(id: 5, icon: "tip4", text: "Roulette has no memory. Past numbers do not affect the next spin."),
        Tip(id: 6, icon: "tip1", text: "If you reach your Take-Profit target, secure your winnings."),
        Tip(id: 7, icon: "tip3", text: "Outside bets give about a 48.6% chance and reduce volatility."),
        Tip(id: 8, icon: "tip2", text: "Do not try to recover everything with one big spin."),
        Tip(id: 9, icon: "tip2", text: "Check table limits before starting. Progression systems break against limits."),
        Tip(id: 10, icon: "tip3", text: "Take a break every 30 minutes. Fatigue leads to impulsive decisions."),
        Tip(id: 11, icon: "tip4", text: "Choose one strategy and follow it for at least 50 spins."),
        Tip(id: 12, icon: "tip4", text: "Hot and cold numbers are a cognitive illusion."),
        Tip(id: 13, icon: "tip3", text: "Record every bet. Your log is your best teacher."),
        Tip(id: 14, icon: "tip1", text: "European roulette is better than American roulette because it has only one zero."),
        Tip(id: 15, icon: "tip2", text: "If you play for fun, treat losses as the price of entertainment."),
        Tip(id: 16, icon: "tip3", text: "Sector bets require knowledge of the wheel layout."),
        Tip(id: 17, icon: "tip4", text: "Do not play when you are angry, tired, or in a rush."),
        Tip(id: 18, icon: "tip3", text: "A losing streak is normal. Math does not guarantee wins every spin."),
        Tip(id: 19, icon: "tip2", text: "Lock in profits gradually. Do not wait for a perfect moment."),
        Tip(id: 20, icon: "tip2", text: "Roulette is entertainment, not a job. Play only what you can afford to lose.")
    ]
    
    static let strategies: [Strategy] = [
        Strategy(
            icon: "strategy1",
            name: "Flat Bet",
            type: "Conservative",
            description: "A fixed bet amount on every spin.",
            risk: .low,
            checklist: [
                "Define your base bet: 1–2% of your bankroll",
                "Choose outside bets or dozens only",
                "Do not change the bet amount after a loss",
                "Set a limit of 50–70 spins",
                "After 5+ losses in a row, take a 2-minute break",
                "Keep a log of every spin and bet type"
            ]
        ),
        Strategy(
            icon: "strategy2",
            name: "D’Alembert",
            type: "Soft Progression",
            description: "+1 unit after a loss, −1 unit after a win.",
            risk: .medium,
            checklist: [
                "Base unit = 1% of your bankroll",
                "Add +1 unit after a loss",
                "Subtract −1 unit after a win",
                "Never go below the base unit",
                "Maximum progression step: +5 units",
                "Play only 1:1 bets"
            ]
        ),
        Strategy(
            icon: "strategy3",
            name: "Fibonacci",
            type: "Sequential Progression",
            description: "Bet according to the sequence 1-1-2-3-5-8.",
            risk: .medium,
            checklist: [
                "Remember the sequence: 1-1-2-3-5-8-13-21",
                "Base unit = 0.5–1% of your bankroll",
                "After a loss, move one step forward",
                "After a win, move two steps back",
                "Do not go beyond 21 units",
                "Play only 1:1 bets"
            ]
        ),
        Strategy(
            icon: "strategy4",
            name: "Paroli",
            type: "Anti-Progression",
            description: "Increase the bet only after a win.",
            risk: .low,
            checklist: [
                "Base bet = 1–2% of your bankroll",
                "After a win, move to the next step",
                "After a loss, reset to the base bet",
                "Maximum 3 increases per cycle",
                "Lock profit when you reach +50%",
                "Track each cycle separately"
            ]
        ),
        Strategy(
            icon: "strategy5",
            name: "1-3-2-6",
            type: "Cyclic Progression",
            description: "Betting chain: 1 → 3 → 2 → 6.",
            risk: .medium,
            checklist: [
                "Remember the chain: 1 → 3 → 2 → 6",
                "Base unit = 1% of your bankroll",
                "Move through the chain only after a win",
                "After a loss, reset to step one",
                "After a full cycle, take a short break",
                "Maximum 3 full cycles per session"
            ]
        ),
        Strategy(
            icon: "strategy6",
            name: "Sector Bets",
            type: "Zone-Based",
            description: "Bets on physical wheel sectors.",
            risk: .medium,
            checklist: [
                "Learn the sector layout on the wheel",
                "Choose one sector for the session",
                "Base bet per number = 0.5% of your bankroll",
                "Do not increase after a loss",
                "After 4+ spins without a hit, take a break",
                "Lock profit at +30%"
            ]
        ),
        Strategy(
            icon: "strategy7",
            name: "Martingale",
            type: "Aggressive",
            description: "Double the bet after every loss.",
            risk: .high,
            checklist: [
                "Use only with strict limits",
                "Base bet should be no more than 0.5% of your bankroll",
                "Double after each loss",
                "Reset to base after a win",
                "Maximum 6 doublings",
                "Stop after losing 10% of your bankroll"
            ]
        )
    ]
}

// MARK: - ViewModel

final class RouletteViewModel: ObservableObject {
    @Published var settings: AppSettings = .defaultSettings {
        didSet { save() }
    }
    
    @Published var currentBalance: Double = AppSettings.defaultSettings.startBank {
        didSet { save() }
    }
    
    @Published var spins: [Spin] = [] {
        didSet { save() }
    }
    
    @Published var checklistItems: [ChecklistItem] = SeedData.strategies[0].checklist.map {
        ChecklistItem(title: $0)
    } {
        didSet { save() }
    }
    
    @Published var selectedStrategyID: String? {
        didSet { save() }
    }
    
    @Published var sessionStartedAt: Date? = Date() {
        didSet { save() }
    }
    
    @Published var sessionEndedAt: Date? {
        didSet { save() }
    }
    
    @Published var isSessionActive: Bool = true {
        didSet { save() }
    }
    
    @Published var betAmountText: String = "10"
    @Published var selectedBetType: BetType = .red
    @Published var selectedStraightNumber: Int = 0
    @Published var activeTip: Tip?
    @Published var isTipPresented: Bool = false
    @Published var errorText: String?
    
    private let storageKey = "roulette_live_track_snapshot_v2"
    private var isLoading = false
    
    init() {
        load()
    }
    
    var numberOptions: [Int] {
        switch settings.rouletteType {
        case .european:
            return [0] + Array(1...36)
        case .american:
            return [-1, 0] + Array(1...36)
        }
    }
    
    var lastSpins: [Spin] {
        Array(spins.suffix(20).reversed())
    }
    
    var totalSpins: Int {
        spins.count
    }
    
    var winRate: Double {
        guard !spins.isEmpty else { return 0 }
        let wins = spins.filter { $0.isWin }.count
        return Double(wins) / Double(spins.count)
    }
    
    var averageBet: Double {
        guard !spins.isEmpty else { return 0 }
        let total = spins.reduce(0) { $0 + $1.betAmount }
        return total / Double(spins.count)
    }
    
    var roi: Double {
        guard settings.startBank > 0 else { return 0 }
        return (currentBalance - settings.startBank) / settings.startBank
    }
    
    var profit: Double {
        currentBalance - settings.startBank
    }
    
    var stopLossProgress: Double {
        let loss = max(0, settings.startBank - currentBalance)
        return min(loss / max(settings.stopLoss, 1), 1)
    }
    
    var takeProfitProgress: Double {
        let currentProfit = max(0, currentBalance - settings.startBank)
        return min(currentProfit / max(settings.takeProfit, 1), 1)
    }
    
    var isStopLossReached: Bool {
        currentBalance <= settings.startBank - settings.stopLoss
    }
    
    var isTakeProfitReached: Bool {
        currentBalance >= settings.startBank + settings.takeProfit
    }
    
    var isInputBlocked: Bool {
        !isSessionActive || isStopLossReached || isTakeProfitReached
    }
    
    var disciplineScore: Double {
        var score = 1.0
        
        if stopLossProgress > 0.8 {
            score -= (stopLossProgress - 0.8) * 1.5
        }
        
        if let started = sessionStartedAt {
            let minutes = Date().timeIntervalSince(started) / 60
            if minutes > Double(settings.maxSessionMinutes) {
                score -= 0.25
            }
        }
        
        return min(max(score, 0), 1)
    }
    
    var checklistProgress: Double {
        guard !checklistItems.isEmpty else { return 0 }
        let done = checklistItems.filter { $0.isDone }.count
        return Double(done) / Double(checklistItems.count)
    }
    
    var bankrollPoints: [Double] {
        [settings.startBank] + spins.map { $0.balanceAfter }
    }
    
    var betDistribution: [(BetCategory, Int)] {
        BetCategory.allCases.map { category in
            let count = spins.filter { $0.betType.category == category }.count
            return (category, count)
        }
    }
    
    func recordSpin(number: Int) {
        guard !isInputBlocked else {
            errorText = "The session is stopped. Start a new session."
            return
        }
        
        let normalizedAmount = betAmountText.replacingOccurrences(of: ",", with: ".")
        
        guard let amount = Double(normalizedAmount), amount > 0 else {
            errorText = "Enter a valid bet amount."
            return
        }
        
        guard amount <= currentBalance else {
            errorText = "The bet cannot be greater than your current balance."
            return
        }
        
        let straightNumber = selectedBetType == .straight ? selectedStraightNumber : nil
        let isWin = selectedBetType.isWin(number: number, straightNumber: straightNumber)
        let delta = isWin ? amount * selectedBetType.profitMultiplier : -amount
        let newBalance = currentBalance + delta
        
        let spin = Spin(
            id: UUID(),
            date: Date(),
            number: number,
            betAmount: amount,
            betType: selectedBetType,
            straightNumber: straightNumber,
            delta: delta,
            balanceAfter: newBalance
        )
        
        currentBalance = newBalance
        spins.append(spin)
        
        if spins.count % 7 == 0 {
            activeTip = SeedData.tips.randomElement()
            withAnimation {
                isTipPresented = true
            }
        }
        
        if isStopLossReached {
            endSession()
            errorText = "Stop-Loss reached. The session has been stopped."
        }

        if isTakeProfitReached {
            endSession()
            errorText = "Take-Profit reached. It is better to secure the result."
        }
    }
    
    func applyStrategy(_ strategy: Strategy) {
        selectedStrategyID = strategy.id
        checklistItems = strategy.checklist.map { ChecklistItem(title: $0) }
        selectedBetType = .red
        
        let baseBet = max(1, settings.startBank * 0.01)
        betAmountText = String(format: "%.0f", baseBet)
    }
    
    func addChecklistItem(_ title: String) {
        let clean = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        checklistItems.append(ChecklistItem(title: clean))
    }
    
    func startNewSession() {
        currentBalance = settings.startBank
        spins = []
        sessionStartedAt = Date()
        sessionEndedAt = nil
        isSessionActive = true
        activeTip = nil
        isTipPresented = false
        errorText = nil
    }
    
    func endSession() {
        sessionEndedAt = Date()
        isSessionActive = false
    }
    
    func resetAllData() {
        UserDefaults.standard.removeObject(forKey: storageKey)
        settings = .defaultSettings
        currentBalance = settings.startBank
        spins = []
        checklistItems = SeedData.strategies[0].checklist.map { ChecklistItem(title: $0) }
        selectedStrategyID = nil
        sessionStartedAt = Date()
        isSessionActive = true
        betAmountText = "10"
        selectedBetType = .red
        selectedStraightNumber = 0
        activeTip = nil
        isTipPresented = false
        errorText = nil
    }
    
    func frequency(for number: Int) -> Int {
        spins.filter { $0.number == number }.count
    }
    
    private func save() {
        guard !isLoading else { return }
        
        let snapshot = AppSnapshot(
            settings: settings,
            currentBalance: currentBalance,
            spins: spins,
            checklistItems: checklistItems,
            selectedStrategyID: selectedStrategyID,
            sessionStartedAt: sessionStartedAt,
            sessionEndedAt: sessionEndedAt,
            isSessionActive: isSessionActive
        )
        
        do {
            let data = try JSONEncoder().encode(snapshot)
            UserDefaults.standard.set(data, forKey: storageKey)
        } catch {
            print("Save error:", error)
        }
    }
    
    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else {
            return
        }
        
        do {
            isLoading = true
            let snapshot = try JSONDecoder().decode(AppSnapshot.self, from: data)
            settings = snapshot.settings
            currentBalance = snapshot.currentBalance
            spins = snapshot.spins
            checklistItems = snapshot.checklistItems
            selectedStrategyID = snapshot.selectedStrategyID
            sessionStartedAt = snapshot.sessionStartedAt
            sessionEndedAt = snapshot.sessionEndedAt
            isSessionActive = snapshot.isSessionActive
            isLoading = false
        } catch {
            isLoading = false
            print("Load error:", error)
        }
    }
}

// MARK: - Root

struct RLMenuView: View {
    @StateObject private var viewModel = RouletteViewModel()
    
    var body: some View {
        TabView {
            LiveTrackerView(viewModel: viewModel)
                .tabItem {
                    Label("Live", systemImage: "dot.radiowaves.left.and.right")
                }
            
            StrategyLibraryView(viewModel: viewModel)
                .tabItem {
                    Label("Strategies", systemImage: "books.vertical")
                }
            
            ChecklistPlannerView(viewModel: viewModel)
                .tabItem {
                    Label("Checklist", systemImage: "checklist")
                }
            
            AnalyticsView(viewModel: viewModel)
                .tabItem {
                    Label("Analytics", systemImage: "chart.line.uptrend.xyaxis")
                }
            
            ProfileSettingsView(viewModel: viewModel)
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle")
                }
        }
        .tint(AppColors.gold)
        .preferredColorScheme(.dark)
    }
}

// MARK: - Live Tracker

struct LiveTrackerView: View {
    @ObservedObject var viewModel: RouletteViewModel
    
    @State private var now = Date()
    
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ZStack {
                    CasinoAppBackground()
                    
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: 16) {
                            SessionPanelView(viewModel: viewModel, now: now)
                            BetInputView(viewModel: viewModel)
                            RouletteGridView(viewModel: viewModel)
                            RecentSpinsView(spins: viewModel.lastSpins)
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.horizontal, 16)
                        .padding(.top, 12)
                        .padding(.bottom, 24)
                    }
                }
                .hideKeyboardOnTap()
            }
            .navigationTitle("Live Tracker")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("New") {
                        viewModel.startNewSession()
                    }
                    .foregroundColor(AppColors.gold)
                }
            }
            .onReceive(timer) { value in
                now = value
            }
            .alert(
                "Attention",
                isPresented: Binding(
                    get: { viewModel.errorText != nil },
                    set: { isPresented in
                        if !isPresented {
                            viewModel.errorText = nil
                        }
                    }
                )
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorText ?? "")
            }
            .overlay(alignment: .bottom) {
                if viewModel.isTipPresented, let tip = viewModel.activeTip {
                    TipBanner(tip: tip) {
                        withAnimation {
                            viewModel.isTipPresented = false
                        }
                    }
                    .padding()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
    }
}
struct SessionPanelView: View {
    @ObservedObject var viewModel: RouletteViewModel
    let now: Date
    
    var body: some View {
        WoodCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Current Balance")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.65))
                        
                        Text(formatMoney(viewModel.currentBalance, currency: viewModel.settings.currency))
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundColor(AppColors.gold)
                        
                        Text("Profit: \(formatMoney(viewModel.profit, currency: viewModel.settings.currency))")
                            .font(.subheadline)
                            .foregroundColor(viewModel.profit >= 0 ? .green : .red)
                    }
                    
                    Spacer()
                    
                    DisciplineCircleView(value: viewModel.disciplineScore)
                }
                
                LimitProgressView(
                    title: "Stop-Loss",
                    value: viewModel.stopLossProgress,
                    text: "\(Int(viewModel.stopLossProgress * 100))%",
                    tint: .red
                )
                
                LimitProgressView(
                    title: "Take-Profit",
                    value: viewModel.takeProfitProgress,
                    text: "\(Int(viewModel.takeProfitProgress * 100))%",
                    tint: AppColors.gold
                )
                
                HStack {
                    Label(sessionTimeText(), systemImage: "timer")
                        .foregroundColor(.white.opacity(0.85))
                    
                    Spacer()
                    
                    Button {
                        viewModel.endSession()
                    } label: {
                        Text("End Session")
                            .font(.subheadline.bold())
                    }
                    .buttonStyle(GoldButtonStyle())
                    .disabled(!viewModel.isSessionActive)
                }
                
                if viewModel.isInputBlocked {
                    Text("Input is locked. A limit has been reached or the session is finished.")
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }
        }
    }
    
    private func sessionTimeText() -> String {
        guard let started = viewModel.sessionStartedAt else {
            return "00:00"
        }
        
        let endDate = viewModel.isSessionActive
            ? now
            : (viewModel.sessionEndedAt ?? now)
        
        let seconds = endDate.timeIntervalSince(started)
        return formatDuration(seconds)
    }
}

struct BetInputView: View {
    @ObservedObject var viewModel: RouletteViewModel
    
    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Bet Input")
                    .font(.headline)
                    .foregroundColor(.white)
                
                TextField("Bet amount", text: $viewModel.betAmountText)
                    .keyboardType(.decimalPad)
                    .padding(12)
                    .background(Color.white.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .foregroundColor(.white)
                
                Picker("Bet Type", selection: $viewModel.selectedBetType) {
                    ForEach(BetType.allCases) { type in
                        Text(type.title).tag(type)
                    }
                }
                .pickerStyle(.menu)
                .tint(AppColors.gold)
                
                if viewModel.selectedBetType == .straight {
                    Picker("Straight Number", selection: $viewModel.selectedStraightNumber) {
                        ForEach(viewModel.numberOptions, id: \.self) { number in
                            Text(numberTitle(number)).tag(number)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(AppColors.gold)
                }
                
                Text("Select the bet, then tap the number that came out.")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.65))
            }
        }
    }
}

struct RouletteGridView: View {
    @ObservedObject var viewModel: RouletteViewModel
    
    private let columns = [
        GridItem(.adaptive(minimum: 48, maximum: 64), spacing: 8)
    ]
    
    var body: some View {
        FeltCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Text("Roulette Number Grid")
                        .font(.headline)
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    
                    Spacer()
                    
                    Text(viewModel.settings.rouletteType.title)
                        .font(.caption.bold())
                        .foregroundColor(AppColors.gold)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(viewModel.numberOptions, id: \.self) { number in
                        Button {
                            viewModel.recordSpin(number: number)
                        } label: {
                            NumberChipView(number: number)
                        }
                        .buttonStyle(.plain)
                        .disabled(viewModel.isInputBlocked)
                    }
                }
                .opacity(viewModel.isInputBlocked ? 0.45 : 1)
            }
        }
    }
}

struct NumberChipView: View {
    let number: Int
    
    var body: some View {
        Group {
            if let uiImage = UIImage(named: assetName) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
            } else {
                // Fallback if the image is missing
                Text(numberTitle(number))
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 38)
                    .background(
                        RoundedRectangle(cornerRadius: 9)
                            .fill(RouletteNumberColor.color(for: number).swiftUIColor)
                    )
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 56)
        .contentShape(Rectangle())
    }
    
    private var assetName: String {
        if number == -1 {
            return "number00"
        } else {
            return "number\(number)"
        }
    }
}
struct RecentSpinsView: View {
    let spins: [Spin]
    
    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Recent Spins")
                    .font(.headline)
                    .foregroundColor(.white)
                
                if spins.isEmpty {
                    Text("No data yet")
                        .foregroundColor(.white.opacity(0.6))
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(spins) { spin in
                                VStack(spacing: 5) {
                                    Text(numberTitle(spin.number))
                                        .font(.headline)
                                        .foregroundColor(.white)
                                        .frame(width: 42, height: 42)
                                        .background(RouletteNumberColor.color(for: spin.number).swiftUIColor)
                                        .clipShape(Circle())
                                        .overlay {
                                            Circle()
                                                .stroke(Color.white.opacity(0.18), lineWidth: 1)
                                        }
                                    
                                    Text(spin.delta >= 0 ? "+\(Int(spin.delta))" : "\(Int(spin.delta))")
                                        .font(.caption2)
                                        .foregroundColor(spin.delta >= 0 ? .green : .red)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

struct TipBanner: View {
    let tip: Tip
    let close: () -> Void
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(tip.icon)
                .resizable()
                .scaledToFit()
                .frame(height: 40)
            
            VStack(alignment: .leading, spacing: 6) {
                Text("TIP")
                    .font(.caption.bold())
                    .foregroundColor(AppColors.gold)
                
                Text(tip.text)
                    .font(.subheadline)
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            Button("×") {
                close()
            }
            .font(.title2.bold())
            .foregroundColor(.white)
        }
        .padding()
        .background(
            ZStack {
                WoodTextureView(opacity: 0.35)
                Color.black.opacity(0.55)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .stroke(AppColors.gold.opacity(0.8), lineWidth: 1)
        }
        .shadow(color: AppColors.gold.opacity(0.25), radius: 18, x: 0, y: 8)
    }
}

// MARK: - Strategy Library

struct StrategyLibraryView: View {
    @ObservedObject var viewModel: RouletteViewModel
    
    private let columns = [
        GridItem(.adaptive(minimum: 145), spacing: 12)
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                CasinoAppBackground()
                
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(SeedData.strategies) { strategy in
                            StrategyCardView(
                                strategy: strategy,
                                isSelected: viewModel.selectedStrategyID == strategy.id
                            ) {
                                viewModel.applyStrategy(strategy)
                            }
                        }
                    }
                    .padding()
                }
            }
            .hideKeyboardOnTap()
            .navigationTitle("Strategy Library")
        }
    }
}

struct StrategyCardView: View {
    let strategy: Strategy
    let isSelected: Bool
    let onApply: () -> Void
    
    var body: some View {
        WoodCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(strategy.icon)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 60)
                   
                    
                    Spacer()
                    
                    Text(strategy.risk.icon)
                        .font(.title3)
                }
                
                Text(strategy.name)
                    .font(.headline)
                    .foregroundColor(.white)
                
                Text(strategy.type)
                    .font(.caption.bold())
                    .foregroundColor(strategy.risk.color)
                
                Text(strategy.description)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.65))
                    .lineLimit(3)
                    .minimumScaleFactor(0.8)
                    .frame(minHeight: 42, alignment: .top)
                
                Button {
                    onApply()
                } label: {
                    Text(isSelected ? "Applied" : "Apply to Session")
                        .font(.caption.bold())
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(GoldButtonStyle())
            }
        }
    }
}

// MARK: - Checklist

struct ChecklistPlannerView: View {
    @ObservedObject var viewModel: RouletteViewModel
    
    @State private var newItemTitle = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                CasinoAppBackground()
                
                ScrollView {
                    VStack(spacing: 16) {
                        GlassCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Session Preparation")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                ProgressView(value: viewModel.checklistProgress)
                                    .tint(AppColors.gold)
                                
                                Text("\(Int(viewModel.checklistProgress * 100))% completed")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.65))
                            }
                        }
                        
                        WoodCard {
                            VStack(spacing: 12) {
                                ForEach($viewModel.checklistItems) { $item in
                                    Toggle(isOn: $item.isDone) {
                                        Text(item.title)
                                            .foregroundColor(.white)
                                            .font(.subheadline)
                                    }
                                    .tint(AppColors.gold)
                                }
                            }
                        }
                        
                        GlassCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Add Custom Item")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                HStack {
                                    TextField("New item", text: $newItemTitle)
                                        .padding(12)
                                        .background(Color.white.opacity(0.12))
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                        .foregroundColor(.white)
                                    
                                    Button {
                                        viewModel.addChecklistItem(newItemTitle)
                                        newItemTitle = ""
                                    } label: {
                                        Image(systemName: "plus")
                                    }
                                    .buttonStyle(GoldButtonStyle())
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
            .hideKeyboardOnTap()
            .navigationTitle("Checklist")
        }
    }
}

// MARK: - Analytics

struct AnalyticsView: View {
    @ObservedObject var viewModel: RouletteViewModel
    
    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                CasinoAppBackground()
                
                ScrollView {
                    VStack(spacing: 16) {
                        LazyVGrid(columns: columns, spacing: 12) {
                            MetricCardView(title: "Balance", value: formatMoney(viewModel.currentBalance, currency: viewModel.settings.currency))
                            MetricCardView(title: "Total Spins", value: "\(viewModel.totalSpins)")
                            MetricCardView(title: "Win Rate", value: "\(Int(viewModel.winRate * 100))%")
                            MetricCardView(title: "ROI", value: "\(Int(viewModel.roi * 100))%")
                            MetricCardView(title: "Average Bet", value: formatMoney(viewModel.averageBet, currency: viewModel.settings.currency))
                            MetricCardView(title: "Discipline", value: "\(Int(viewModel.disciplineScore * 100))%")
                        }
                        
                        GlassCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Bankroll Dynamics")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                BankrollLineChart(points: viewModel.bankrollPoints)
                                    .frame(height: 180)
                            }
                        }
                        
                        GlassCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Bet Distribution")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                BetDistributionPieView(data: viewModel.betDistribution)
                                    .frame(height: 180)
                            }
                        }
                        
                        FeltCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Number Heatmap")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                HeatmapView(
                                    numbers: viewModel.numberOptions,
                                    countProvider: { viewModel.frequency(for: $0) }
                                )
                            }
                        }
                    }
                    .padding()
                }
            }
            .hideKeyboardOnTap()
            .navigationTitle("Analytics")
        }
    }
}

struct MetricCardView: View {
    let title: String
    let value: String
    
    var body: some View {
        WoodCard {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.65))
                
                Text(value)
                    .font(.title3.bold())
                    .foregroundColor(AppColors.gold)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct BankrollLineChart: View {
    let points: [Double]
    
    var body: some View {
        GeometryReader { geometry in
            if points.count < 2 {
                Text("Not enough data")
                    .foregroundColor(.white.opacity(0.65))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                let minValue = points.min() ?? 0
                let maxValue = points.max() ?? 1
                let range = Swift.max(maxValue - minValue, 1)
                
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.05))
                    
                    Path { path in
                        for index in points.indices {
                            let x = geometry.size.width * CGFloat(index) / CGFloat(Swift.max(points.count - 1, 1))
                            let normalized = (points[index] - minValue) / range
                            let y = geometry.size.height - CGFloat(normalized) * geometry.size.height
                            
                            if index == points.startIndex {
                                path.move(to: CGPoint(x: x, y: y))
                            } else {
                                path.addLine(to: CGPoint(x: x, y: y))
                            }
                        }
                    }
                    .stroke(Color.green, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                }
            }
        }
    }
}

struct BetDistributionPieView: View {
    let data: [(BetCategory, Int)]
    
    private let colors: [Color] = [.red, .yellow, .green, .blue]
    
    var body: some View {
        let total = data.reduce(0) { $0 + $1.1 }
        
        if total == 0 {
            Text("No data")
                .foregroundColor(.white.opacity(0.65))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 18) {
                    pieView(total: total)
                    legendView
                }
                
                VStack(spacing: 14) {
                    pieView(total: total)
                    legendView
                }
            }
        }
    }
    
    private func pieView(total: Int) -> some View {
        ZStack {
            ForEach(Array(slices.enumerated()), id: \.offset) { index, slice in
                PieSliceShape(
                    startAngle: .degrees(slice.start * 360 - 90),
                    endAngle: .degrees(slice.end * 360 - 90)
                )
                .fill(colors[index % colors.count])
            }
            
            Circle()
                .fill(Color.black.opacity(0.7))
                .frame(width: 70, height: 70)
            
            VStack(spacing: 2) {
                Text("\(total)")
                    .font(.headline)
                    .foregroundColor(AppColors.gold)
                
                Text("spins")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.6))
            }
        }
    }

    private var legendView: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(Array(data.enumerated()), id: \.offset) { index, item in
                HStack {
                    Circle()
                        .fill(colors[index % colors.count])
                        .frame(width: 8, height: 8)
                    
                    Text("\(item.0.title): \(item.1)")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
        }
    }
    
    private var slices: [(category: BetCategory, count: Int, start: Double, end: Double)] {
        let total = data.reduce(0) { $0 + $1.1 }
        guard total > 0 else { return [] }
        
        var result: [(BetCategory, Int, Double, Double)] = []
        var start = 0.0
        
        for item in data where item.1 > 0 {
            let end = start + Double(item.1) / Double(total)
            result.append((item.0, item.1, start, end))
            start = end
        }
        
        return result
    }
}

struct PieSliceShape: Shape {
    let startAngle: Angle
    let endAngle: Angle
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = Swift.min(rect.width, rect.height) / 2
        
        path.move(to: center)
        path.addArc(
            center: center,
            radius: radius,
            startAngle: startAngle,
            endAngle: endAngle,
            clockwise: false
        )
        path.closeSubpath()
        
        return path
    }
}

struct HeatmapView: View {
    let numbers: [Int]
    let countProvider: (Int) -> Int
    
    private let columns = [
        GridItem(.adaptive(minimum: 38, maximum: 54), spacing: 6)
    ]
    var body: some View {
        let maxCount = Swift.max(numbers.map(countProvider).max() ?? 0, 1)
        
        LazyVGrid(columns: columns, spacing: 6) {
            ForEach(numbers, id: \.self) { number in
                let count = countProvider(number)
                let ratio = Double(count) / Double(maxCount)
                
                VStack(spacing: 2) {
                    Text(numberTitle(number))
                        .font(.caption.bold())
                        .foregroundColor(.white)
                    
                    Text("\(count)")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.65))
                }
                .frame(maxWidth: .infinity)
                .frame(height: 42)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(heatColor(count: count, ratio: ratio))
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                }
            }
        }
    }
    
    private func heatColor(count: Int, ratio: Double) -> Color {
        if count == 0 {
            return Color.blue.opacity(0.25)
        }
        
        if ratio < 0.34 {
            return Color.blue.opacity(0.45)
        } else if ratio < 0.67 {
            return Color.orange.opacity(0.65)
        } else {
            return Color.red.opacity(0.8)
        }
    }
}

// MARK: - Profile Settings

struct ProfileSettingsView: View {
    @ObservedObject var viewModel: RouletteViewModel
    
    var body: some View {
        NavigationStack {
            ZStack {
                CasinoAppBackground()
                    
                Form {
                    Section("Profile") {
                        TextField("Player name", text: $viewModel.settings.playerName)
                        TextField("Currency", text: $viewModel.settings.currency)
                    }
                    .hideKeyboardOnTap()
                    Section("Session Limits") {
                        TextField("Starting bankroll", value: $viewModel.settings.startBank, format: .number)
                            .keyboardType(.decimalPad)
                        
                        TextField("Stop-Loss", value: $viewModel.settings.stopLoss, format: .number)
                            .keyboardType(.decimalPad)
                        
                        TextField("Take-Profit", value: $viewModel.settings.takeProfit, format: .number)
                            .keyboardType(.decimalPad)
                        
                        TextField("Max session time, min", value: $viewModel.settings.maxSessionMinutes, format: .number)
                            .keyboardType(.numberPad)
                    }
                    .hideKeyboardOnTap()
                    Section("Tracker") {
                        Picker("Roulette type", selection: $viewModel.settings.rouletteType) {
                            ForEach(RouletteWheelType.allCases) { type in
                                Text(type.title).tag(type)
                            }
                        }
                    }
                    
                    Section("Data") {
                        Button(role: .destructive) {
                            viewModel.resetAllData()
                        } label: {
                            Text("Reset All Data")
                        }
                    }
                }
                .scrollContentBackground(.hidden)
                
            }
           
            .navigationTitle("Profile")
        }
    }
}

// MARK: - Shared UI

enum AppColors {
    static let gold = Color(red: 0.83, green: 0.68, blue: 0.22)
    static let darkGreen = Color(red: 0.02, green: 0.12, blue: 0.06)
    static let velvetBlack = Color(red: 0.03, green: 0.03, blue: 0.03)
}

struct CasinoAppBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    AppColors.velvetBlack,
                    AppColors.darkGreen,
                    Color.black
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            FeltTextureView(opacity: 0.22)
            
            RadialGradient(
                colors: [
                    Color.green.opacity(0.22),
                    Color.clear
                ],
                center: .bottomLeading,
                startRadius: 40,
                endRadius: 420
            )
        }
        .ignoresSafeArea()
    }
}

struct FeltTextureView: View {
    let opacity: Double
    
    var body: some View {
        GeometryReader { proxy in
            Image("felt_texture")
                .resizable()
                .scaledToFill()
                .frame(width: proxy.size.width, height: proxy.size.height)
                .clipped()
                .opacity(opacity)
                .blendMode(.overlay)
        }
        .clipped()
        .allowsHitTesting(false)
    }
}

struct WoodTextureView: View {
    let opacity: Double
    
    var body: some View {
        GeometryReader { proxy in
            Image("wood_texture")
                .resizable()
                .scaledToFill()
                .frame(width: proxy.size.width, height: proxy.size.height)
                .clipped()
                .opacity(opacity)
                .blendMode(.overlay)
        }
        .clipped()
        .allowsHitTesting(false)
    }
}

struct GlassCard<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.black.opacity(0.42))
            )
            .overlay {
                RoundedRectangle(cornerRadius: 18)
                    .stroke(AppColors.gold.opacity(0.35), lineWidth: 1)
            }
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .shadow(color: .black.opacity(0.35), radius: 12, x: 0, y: 6)
    }
}

struct WoodCard<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(
                ZStack {
                    WoodTextureView(opacity: 0.45)
                    
                    LinearGradient(
                        colors: [
                            Color.black.opacity(0.72),
                            Color(red: 0.16, green: 0.08, blue: 0.04).opacity(0.72)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay {
                RoundedRectangle(cornerRadius: 18)
                    .stroke(AppColors.gold.opacity(0.45), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.38), radius: 14, x: 0, y: 7)
    }
}

struct FeltCard<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(
                ZStack {
                    FeltTextureView(opacity: 0.55)
                    
                    LinearGradient(
                        colors: [
                            Color.green.opacity(0.25),
                            Color.black.opacity(0.65)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay {
                RoundedRectangle(cornerRadius: 18)
                    .stroke(AppColors.gold.opacity(0.5), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.4), radius: 14, x: 0, y: 7)
    }
}

struct GoldButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.bold())
            .foregroundColor(.black)
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(
                LinearGradient(
                    colors: [
                        Color.yellow,
                        AppColors.gold
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .opacity(configuration.isPressed ? 0.7 : 1)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
    }
}

struct LimitProgressView: View {
    let title: String
    let value: Double
    let text: String
    let tint: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
                
                Spacer()
                
                Text(text)
                    .font(.caption.bold())
                    .foregroundColor(.white.opacity(0.8))
            }
            
            ProgressView(value: value)
                .tint(tint)
        }
    }
}

struct DisciplineCircleView: View {
    let value: Double
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.18), lineWidth: 8)
            
            Circle()
                .trim(from: 0, to: value)
                .stroke(
                    value > 0.7 ? Color.green : value > 0.4 ? AppColors.gold : Color.red,
                    style: StrokeStyle(lineWidth: 8, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
            
            VStack(spacing: 2) {
                Text("\(Int(value * 100))%")
                    .font(.caption.bold())
                    .foregroundColor(.white)
                
                Text("plan")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .frame(width: 72, height: 72)
    }
}

// MARK: - Helpers

func numberTitle(_ number: Int) -> String {
    number == -1 ? "00" : "\(number)"
}

func formatMoney(_ value: Double, currency: String) -> String {
    "\(currency) \(String(format: "%.0f", value))"
}

func formatDuration(_ seconds: TimeInterval) -> String {
    let totalSeconds = max(Int(seconds), 0)
    let minutes = totalSeconds / 60
    let seconds = totalSeconds % 60
    return String(format: "%02d:%02d", minutes, seconds)
}
