import SwiftUI
import Foundation

// MARK: - App Entry

@main
struct RouletteLiveTrackApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

// MARK: - Models

enum RouletteWheelType: String, CaseIterable, Codable, Identifiable {
    case european
    case american
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .european: return "Европейская 0"
        case .american: return "Американская 0/00"
        }
    }
}

enum RouletteNumberColor: String, Codable {
    case red
    case black
    case green
    
    static let redNumbers: Set<Int> = [
        1, 3, 5, 7, 9, 12, 14, 16, 18,
        19, 21, 23, 25, 27, 30, 32, 34, 36
    ]
    
    static func color(for number: Int) -> RouletteNumberColor {
        if number == 0 || number == -1 {
            return .green
        }
        return redNumbers.contains(number) ? .red : .black
    }
    
    var swiftUIColor: Color {
        switch self {
        case .red:
            return Color(red: 0.72, green: 0.02, blue: 0.02)
        case .black:
            return Color.black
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
        case .outside: return "Внешние"
        case .dozensColumns: return "Дюжины/Колонны"
        case .cornersSplits: return "Углы/Сплиты"
        case .straight: return "Прямые числа"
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
        case .red: return "Красное"
        case .black: return "Чёрное"
        case .even: return "Чётное"
        case .odd: return "Нечётное"
        case .low: return "1–18"
        case .high: return "19–36"
        case .dozen1: return "1-я дюжина"
        case .dozen2: return "2-я дюжина"
        case .dozen3: return "3-я дюжина"
        case .column1: return "1-я колонна"
        case .column2: return "2-я колонна"
        case .column3: return "3-я колонна"
        case .straight: return "Прямое число"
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
        case .low: return "Низкий"
        case .medium: return "Средний"
        case .high: return "Высокий"
        }
    }
    
    var icon: String {
        switch self {
        case .low: return "🟢"
        case .medium: return "🟡"
        case .high: return "🔴"
        }
    }
    
    var color: Color {
        switch self {
        case .low: return .green
        case .medium: return .yellow
        case .high: return .red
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
    var isSessionActive: Bool
}

// MARK: - Seed Data

enum SeedData {
    static let tips: [Tip] = [
        Tip(id: 1, icon: "💡", text: "Не ставь на Зеро слишком часто. Вероятность выигрыша всего 2.7%."),
        Tip(id: 2, icon: "⚠️", text: "После 3 проигрышей подряд — остановись на 60 секунд."),
        Tip(id: 3, icon: "📊", text: "Удвоение ставки не меняет математику. Лимит стола всё равно остановит прогрессию."),
        Tip(id: 4, icon: "💡", text: "Ставь только 1–2% от банка на один спин."),
        Tip(id: 5, icon: "🧠", text: "Рулетка не имеет памяти. Прошлые числа не влияют на следующий спин."),
        Tip(id: 6, icon: "💰", text: "Если достиг Take-Profit — забирай выигрыш."),
        Tip(id: 7, icon: "📊", text: "Внешние ставки дают шанс около 48.6% и сглаживают волатильность."),
        Tip(id: 8, icon: "⚠️", text: "Не пытайся отыграться одним большим спином."),
        Tip(id: 9, icon: "📋", text: "Проверь лимиты стола перед началом."),
        Tip(id: 10, icon: "⏱", text: "Делай перерыв каждые 30 минут."),
        Tip(id: 11, icon: "🎯", text: "Выбери одну стратегию и следуй ей минимум 50 спинов."),
        Tip(id: 12, icon: "🧠", text: "Горячие и холодные числа — когнитивная иллюзия."),
        Tip(id: 13, icon: "📝", text: "Записывай каждую ставку. Журнал — твой лучший учитель."),
        Tip(id: 14, icon: "✅", text: "Европейская рулетка выгоднее американской из-за одного зеро."),
        Tip(id: 15, icon: "🎮", text: "Если играешь ради развлечения — считай проигрыш платой за эмоции."),
        Tip(id: 16, icon: "📊", text: "Секторные ставки требуют знания колеса."),
        Tip(id: 17, icon: "🧘", text: "Не играй, когда злишься, устал или торопишься."),
        Tip(id: 18, icon: "📉", text: "Проигрышная серия — это норма."),
        Tip(id: 19, icon: "💰", text: "Фиксируй прибыль частями."),
        Tip(id: 20, icon: "⚠️", text: "Рулетка — развлечение, а не работа.")
    ]
    
    static let strategies: [Strategy] = [
        Strategy(
            icon: "🪙",
            name: "Флэт-бет",
            type: "Консервативная",
            description: "Фиксированная сумма на каждый спин.",
            risk: .low,
            checklist: [
                "Определи базовую ставку: 1–2% от банкролла",
                "Выбери только внешние зоны или дюжины",
                "Не меняй сумму ставки после проигрыша",
                "Установи лимит 50–70 спинов",
                "При серии 5+ проигрышей сделай паузу 2 минуты",
                "Веди журнал каждого спина"
            ]
        ),
        Strategy(
            icon: "📈",
            name: "Д’Аламбер",
            type: "Мягкая прогрессия",
            description: "+1 единица после проигрыша, −1 после выигрыша.",
            risk: .medium,
            checklist: [
                "Базовая единица = 1% от банкролла",
                "+1 единица после проигрыша",
                "−1 единица после выигрыша",
                "Не опускайся ниже базовой единицы",
                "Максимальный шаг: +5 единиц",
                "Играй только на ставках 1:1"
            ]
        ),
        Strategy(
            icon: "🌀",
            name: "Фибоначчи",
            type: "Последовательная прогрессия",
            description: "Ставка по последовательности 1-1-2-3-5-8.",
            risk: .medium,
            checklist: [
                "Запомни последовательность 1-1-2-3-5-8-13-21",
                "Базовая единица = 0.5–1% от банкролла",
                "После проигрыша шаг вперёд",
                "После выигрыша два шага назад",
                "Не заходи дальше 21 единицы",
                "Играй только на ставках 1:1"
            ]
        ),
        Strategy(
            icon: "🪜",
            name: "Пароли",
            type: "Анти-прогрессия",
            description: "Увеличение ставки только после выигрыша.",
            risk: .low,
            checklist: [
                "Базовая ставка = 1–2% от банка",
                "После выигрыша переходи к следующему шагу",
                "После проигрыша сброс к базе",
                "Максимум 3 удвоения в цикле",
                "Фиксируй профит при +50%",
                "Отмечай каждый цикл отдельно"
            ]
        ),
        Strategy(
            icon: "🔢",
            name: "1-3-2-6",
            type: "Циклическая",
            description: "Цепочка ставок 1 → 3 → 2 → 6.",
            risk: .medium,
            checklist: [
                "Запомни цепочку 1 → 3 → 2 → 6",
                "Базовая единица = 1% от банкролла",
                "Двигайся по цепочке только после выигрыша",
                "После проигрыша сброс к первому шагу",
                "После полного цикла сделай паузу",
                "Максимум 3 полных цикла за сессию"
            ]
        ),
        Strategy(
            icon: "🎡",
            name: "Секторные",
            type: "Зональная",
            description: "Ставки на физические сектора колеса.",
            risk: .medium,
            checklist: [
                "Изучи расположение секторов на колесе",
                "Выбери один сектор на сессию",
                "Базовая ставка на номер = 0.5% от банкролла",
                "Не повышай ставку после проигрыша",
                "При 4+ спинах без попадания сделай паузу",
                "Фиксируй профит при +30%"
            ]
        ),
        Strategy(
            icon: "⚠️",
            name: "Мартингейл",
            type: "Агрессивная",
            description: "Удвоение после каждого проигрыша.",
            risk: .high,
            checklist: [
                "Использовать только с жёсткими лимитами",
                "Базовая ставка не более 0.5% от банкролла",
                "После проигрыша удвоение",
                "После выигрыша сброс к базе",
                "Максимум 6 удвоений",
                "При потере 10% банкролла — стоп"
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
    
    @Published var isSessionActive: Bool = true {
        didSet { save() }
    }
    
    @Published var betAmountText: String = "10"
    @Published var selectedBetType: BetType = .red
    @Published var selectedStraightNumber: Int = 0
    @Published var activeTip: Tip?
    @Published var isTipPresented: Bool = false
    @Published var errorText: String?
    
    private let storageKey = "roulette_live_track_snapshot_v1"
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
            errorText = "Сессия остановлена. Начни новую сессию."
            return
        }
        
        let normalizedAmount = betAmountText.replacingOccurrences(of: ",", with: ".")
        
        guard let amount = Double(normalizedAmount), amount > 0 else {
            errorText = "Введите корректную сумму ставки."
            return
        }
        
        guard amount <= currentBalance else {
            errorText = "Ставка не может быть больше текущего баланса."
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
            isSessionActive = false
            errorText = "Stop-Loss достигнут. Сессия остановлена."
        }
        
        if isTakeProfitReached {
            isSessionActive = false
            errorText = "Take-Profit достигнут. Лучше зафиксировать результат."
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
        isSessionActive = true
        activeTip = nil
        isTipPresented = false
        errorText = nil
    }
    
    func endSession() {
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
            isSessionActive = snapshot.isSessionActive
            isLoading = false
        } catch {
            isLoading = false
            print("Load error:", error)
        }
    }
}

// MARK: - Root

struct ContentView: View {
    @StateObject private var viewModel = RouletteViewModel()
    
    var body: some View {
        TabView {
            LiveTrackerView(viewModel: viewModel)
                .tabItem {
                    Label("Live", systemImage: "dot.radiowaves.left.and.right")
                }
            
            StrategyLibraryView(viewModel: viewModel)
                .tabItem {
                    Label("Стратегии", systemImage: "books.vertical")
                }
            
            ChecklistPlannerView(viewModel: viewModel)
                .tabItem {
                    Label("Чек-лист", systemImage: "checklist")
                }
            
            AnalyticsView(viewModel: viewModel)
                .tabItem {
                    Label("Аналитика", systemImage: "chart.line.uptrend.xyaxis")
                }
            
            SettingsView(viewModel: viewModel)
                .tabItem {
                    Label("Профиль", systemImage: "person.crop.circle")
                }
        }
        .tint(.yellow)
    }
}

// MARK: - Live Tracker

struct LiveTrackerView: View {
    @ObservedObject var viewModel: RouletteViewModel
    
    @State private var now = Date()
    
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        NavigationStack {
            ZStack {
                CasinoBackground()
                
                ScrollView {
                    VStack(spacing: 16) {
                        SessionPanelView(viewModel: viewModel, now: now)
                        
                        BetInputView(viewModel: viewModel)
                        
                        RouletteGridView(viewModel: viewModel)
                        
                        RecentSpinsView(spins: viewModel.lastSpins)
                    }
                    .padding()
                }
            }
            .navigationTitle("Roulette Live Track")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Новая") {
                        viewModel.startNewSession()
                    }
                }
            }
            .onReceive(timer) { value in
                now = value
            }
            .alert(
                "Внимание",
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
        CasinoCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Баланс")
                            .foregroundColor(.secondary)
                        
                        Text(formatMoney(viewModel.currentBalance, currency: viewModel.settings.currency))
                            .font(.title.bold())
                        
                        Text("Профит: \(formatMoney(viewModel.profit, currency: viewModel.settings.currency))")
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
                    tint: .yellow
                )
                
                HStack {
                    Label(sessionTimeText(), systemImage: "timer")
                    
                    Spacer()
                    
                    Button {
                        viewModel.endSession()
                    } label: {
                        Text("⏹ Завершить")
                            .font(.subheadline.bold())
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(!viewModel.isSessionActive)
                }
                
                if viewModel.isInputBlocked {
                    Text("Ввод заблокирован. Лимит достигнут или сессия завершена.")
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
        
        let seconds = now.timeIntervalSince(started)
        return formatDuration(seconds)
    }
}

struct BetInputView: View {
    @ObservedObject var viewModel: RouletteViewModel
    
    var body: some View {
        CasinoCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Ввод ставки")
                    .font(.headline)
                
                TextField("Сумма ставки", text: $viewModel.betAmountText)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)
                
                Picker("Тип ставки", selection: $viewModel.selectedBetType) {
                    ForEach(BetType.allCases) { type in
                        Text(type.title).tag(type)
                    }
                }
                .pickerStyle(.menu)
                
                if viewModel.selectedBetType == .straight {
                    Picker("Число", selection: $viewModel.selectedStraightNumber) {
                        ForEach(viewModel.numberOptions, id: \.self) { number in
                            Text(numberTitle(number)).tag(number)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                Text("Теперь нажми на выпавшее число в сетке ниже.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct RouletteGridView: View {
    @ObservedObject var viewModel: RouletteViewModel
    
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 6)
    
    var body: some View {
        CasinoCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Сетка чисел рулетки")
                    .font(.headline)
                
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
        Text(numberTitle(number))
            .font(.system(size: 18, weight: .bold, design: .rounded))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(RouletteNumberColor.color(for: number).swiftUIColor)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.white.opacity(0.15), lineWidth: 1)
            }
    }
}

struct RecentSpinsView: View {
    let spins: [Spin]
    
    var body: some View {
        CasinoCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("История последних спинов")
                    .font(.headline)
                
                if spins.isEmpty {
                    Text("Пока нет данных")
                        .foregroundColor(.secondary)
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(spins) { spin in
                                VStack(spacing: 4) {
                                    Text(numberTitle(spin.number))
                                        .font(.headline)
                                        .foregroundColor(.white)
                                        .frame(width: 42, height: 42)
                                        .background(RouletteNumberColor.color(for: spin.number).swiftUIColor)
                                        .clipShape(Circle())
                                    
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
            Text(tip.icon)
                .font(.largeTitle)
            
            VStack(alignment: .leading, spacing: 6) {
                Text("TIP")
                    .font(.caption.bold())
                    .foregroundColor(.yellow)
                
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
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.yellow.opacity(0.7), lineWidth: 1)
        }
    }
}

// MARK: - Strategies

struct StrategyLibraryView: View {
    @ObservedObject var viewModel: RouletteViewModel
    
    private let columns = [
        GridItem(.adaptive(minimum: 160), spacing: 12)
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                CasinoBackground()
                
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
            .navigationTitle("База стратегий")
        }
    }
}

struct StrategyCardView: View {
    let strategy: Strategy
    let isSelected: Bool
    let onApply: () -> Void
    
    var body: some View {
        CasinoCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(strategy.icon)
                        .font(.largeTitle)
                    
                    Spacer()
                    
                    Text(strategy.risk.icon)
                }
                
                Text(strategy.name)
                    .font(.headline)
                
                Text(strategy.type)
                    .font(.caption)
                    .foregroundColor(strategy.risk.color)
                
                Text(strategy.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(minHeight: 36, alignment: .top)
                
                Button {
                    onApply()
                } label: {
                    Text(isSelected ? "Применено" : "📌 Применить")
                        .font(.caption.bold())
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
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
                CasinoBackground()
                
                ScrollView {
                    VStack(spacing: 16) {
                        CasinoCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Подготовка к сессии")
                                    .font(.headline)
                                
                                ProgressView(value: viewModel.checklistProgress)
                                    .tint(.yellow)
                                
                                Text("\(Int(viewModel.checklistProgress * 100))% готово")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        CasinoCard {
                            VStack(spacing: 12) {
                                ForEach($viewModel.checklistItems) { $item in
                                    Toggle(item.title, isOn: $item.isDone)
                                }
                            }
                        }
                        
                        CasinoCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Добавить свой пункт")
                                    .font(.headline)
                                
                                HStack {
                                    TextField("Новый пункт", text: $newItemTitle)
                                        .textFieldStyle(.roundedBorder)
                                    
                                    Button {
                                        viewModel.addChecklistItem(newItemTitle)
                                        newItemTitle = ""
                                    } label: {
                                        Image(systemName: "plus")
                                    }
                                    .buttonStyle(.borderedProminent)
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Чек-лист")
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
                CasinoBackground()
                
                ScrollView {
                    VStack(spacing: 16) {
                        LazyVGrid(columns: columns, spacing: 12) {
                            MetricCardView(title: "Баланс", value: formatMoney(viewModel.currentBalance, currency: viewModel.settings.currency))
                            MetricCardView(title: "Всего спинов", value: "\(viewModel.totalSpins)")
                            MetricCardView(title: "Win Rate", value: "\(Int(viewModel.winRate * 100))%")
                            MetricCardView(title: "ROI", value: "\(Int(viewModel.roi * 100))%")
                            MetricCardView(title: "Средняя ставка", value: formatMoney(viewModel.averageBet, currency: viewModel.settings.currency))
                            MetricCardView(title: "Дисциплина", value: "\(Int(viewModel.disciplineScore * 100))%")
                        }
                        
                        CasinoCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Динамика банка")
                                    .font(.headline)
                                
                                BankrollLineChart(points: viewModel.bankrollPoints)
                                    .frame(height: 180)
                            }
                        }
                        
                        CasinoCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Распределение ставок")
                                    .font(.headline)
                                
                                BetDistributionPieView(data: viewModel.betDistribution)
                                    .frame(height: 180)
                            }
                        }
                        
                        CasinoCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Тепловая карта чисел")
                                    .font(.headline)
                                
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
            .navigationTitle("Аналитика")
        }
    }
}

struct MetricCardView: View {
    let title: String
    let value: String
    
    var body: some View {
        CasinoCard {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.title3.bold())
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
                Text("Недостаточно данных")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                let minValue = points.min() ?? 0
                let maxValue = points.max() ?? 1
                let range = Swift.max(maxValue - minValue, 1)
                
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
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.05))
                )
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
            Text("Нет данных")
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            HStack(spacing: 18) {
                ZStack {
                    ForEach(Array(slices.enumerated()), id: \.offset) { index, slice in
                        PieSliceShape(
                            startAngle: .degrees(slice.start * 360 - 90),
                            endAngle: .degrees(slice.end * 360 - 90)
                        )
                        .fill(colors[index % colors.count])
                    }
                    
                    Circle()
                        .fill(Color.black.opacity(0.65))
                        .frame(width: 70, height: 70)
                    
                    Text("\(total)")
                        .font(.headline)
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(Array(data.enumerated()), id: \.offset) { index, item in
                        HStack {
                            Circle()
                                .fill(colors[index % colors.count])
                                .frame(width: 8, height: 8)
                            
                            Text("\(item.0.title): \(item.1)")
                                .font(.caption)
                        }
                    }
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
    
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 6)
    
    var body: some View {
        let maxCount = Swift.max(numbers.map(countProvider).max() ?? 0, 1)
        
        LazyVGrid(columns: columns, spacing: 6) {
            ForEach(numbers, id: \.self) { number in
                let count = countProvider(number)
                let ratio = Double(count) / Double(maxCount)
                
                VStack(spacing: 2) {
                    Text(numberTitle(number))
                        .font(.caption.bold())
                    
                    Text("\(count)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 42)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(count == 0 ? Color.gray.opacity(0.15) : Color.orange.opacity(0.25 + ratio * 0.75))
                )
            }
        }
    }
}

// MARK: - Settings

struct SettingsView: View {
    @ObservedObject var viewModel: RouletteViewModel
    
    var body: some View {
        NavigationStack {
            ZStack {
                CasinoBackground()
                
                Form {
                    Section("Профиль") {
                        TextField("Имя", text: $viewModel.settings.playerName)
                        TextField("Валюта", text: $viewModel.settings.currency)
                    }
                    
                    Section("Лимиты сессии") {
                        TextField("Стартовый банк", value: $viewModel.settings.startBank, format: .number)
                            .keyboardType(.decimalPad)
                        
                        TextField("Stop-Loss", value: $viewModel.settings.stopLoss, format: .number)
                            .keyboardType(.decimalPad)
                        
                        TextField("Take-Profit", value: $viewModel.settings.takeProfit, format: .number)
                            .keyboardType(.decimalPad)
                        
                        TextField("Макс. время, мин", value: $viewModel.settings.maxSessionMinutes, format: .number)
                            .keyboardType(.numberPad)
                    }
                    
                    Section("Рулетка") {
                        Picker("Тип рулетки", selection: $viewModel.settings.rouletteType) {
                            ForEach(RouletteWheelType.allCases) { type in
                                Text(type.title).tag(type)
                            }
                        }
                    }
                    
                    Section("Данные") {
                        Button(role: .destructive) {
                            viewModel.resetAllData()
                        } label: {
                            Text("Сбросить всё")
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Профиль")
        }
    }
}

// MARK: - Shared UI

struct CasinoBackground: View {
    var body: some View {
        LinearGradient(
            colors: [
                Color.black,
                Color(red: 0.02, green: 0.09, blue: 0.04)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

struct CasinoCard<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.white.opacity(0.92))
            )
            .overlay {
                RoundedRectangle(cornerRadius: 18)
                    .stroke(Color.yellow.opacity(0.35), lineWidth: 1)
            }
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
                
                Spacer()
                
                Text(text)
                    .font(.caption.bold())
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
                .stroke(Color.gray.opacity(0.25), lineWidth: 8)
            
            Circle()
                .trim(from: 0, to: value)
                .stroke(
                    value > 0.7 ? Color.green : value > 0.4 ? Color.yellow : Color.red,
                    style: StrokeStyle(lineWidth: 8, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
            
            VStack(spacing: 2) {
                Text("\(Int(value * 100))%")
                    .font(.caption.bold())
                
                Text("план")
                    .font(.caption2)
                    .foregroundColor(.secondary)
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