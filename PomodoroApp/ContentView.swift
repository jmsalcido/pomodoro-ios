import SwiftUI

enum PomodoroPhase {
    case work
    case breakTime

    var title: String {
        switch self {
        case .work: return "Focus"
        case .breakTime: return "Break"
        }
    }

    var color: Color {
        switch self {
        case .work: return .red
        case .breakTime: return .green
        }
    }
}

struct ContentView: View {
    // Durations
    private let workDuration: TimeInterval = 25 * 60
    private let breakDuration: TimeInterval = 5 * 60

    // Timer state
    @State private var phase: PomodoroPhase = .work
    @State private var remaining: TimeInterval = 25 * 60
    @State private var isRunning: Bool = false
    @State private var timer: Timer?

    // Daily stats
    @AppStorage("workSessionsToday") private var workSessionsToday: Int = 0
    @AppStorage("breaksToday") private var breaksToday: Int = 0
    @AppStorage("lastStatsDate") private var lastStatsDate: String = ""

    private var todayString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [
                    Color.black,
                    Color(red: 0.05, green: 0.06, blue: 0.12)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Pomodoro")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(.white)

                        HStack(spacing: 8) {
                            Circle()
                                .fill(phase == .work ? Color.red : Color.green)
                                .frame(width: 8, height: 8)
                            Text(phase.title.uppercased())
                                .font(.caption.bold())
                                .foregroundColor(.white.opacity(0.7))
                            Spacer()
                            Text(isRunning ? "Running" : "Paused")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.5))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    // Center block: timer + primary button
                    VStack(spacing: 18) {
                        ZStack {
                            Circle()
                                .strokeBorder(
                                    Color.white.opacity(0.08),
                                    lineWidth: 20
                                )

                            Circle()
                                .trim(from: 0, to: progress)
                                .stroke(
                                    AngularGradient(
                                        gradient: Gradient(colors: [
                                            phase == .work ? Color.red : Color.green,
                                            Color.purple
                                        ]),
                                        center: .center
                                    ),
                                    style: StrokeStyle(lineWidth: 20, lineCap: .round)
                                )
                                .rotationEffect(.degrees(-90))
                                .animation(.easeInOut(duration: 0.3), value: progress)

                            VStack(spacing: 8) {
                                Text(formattedTime)
                                    .font(.system(size: 48, weight: .bold, design: .rounded))
                                    .monospacedDigit()
                                    .foregroundColor(.white)

                                Text(phase == .work ? "Focus time" : "Take a breather")
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.6))
                            }
                        }
                        .frame(width: 250, height: 250)

                        Button {
                            toggleTimer()
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: isRunning ? "pause.fill" : "play.fill")
                                    .font(.body.weight(.semibold))
                                Text(isRunning ? "Pause" : "Start")
                                    .font(.body.weight(.semibold))
                            }
                            .padding(.horizontal, 32)
                            .padding(.vertical, 14)
                            .background(
                                Capsule(style: .continuous)
                                    .fill(phase == .work ? Color.red : Color.green)
                            )
                            .foregroundColor(.white)
                        }
                    }
                    .frame(maxWidth: .infinity)

                    // Stats card
                    VStack(spacing: 16) {
                        HStack {
                            Text("Today")
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(.white.opacity(0.7))
                            Spacer()
                        }

                        HStack(spacing: 16) {
                            statTile(
                                title: "Focus blocks",
                                value: workSessionsToday,
                                color: .red
                            )
                            statTile(
                                title: "Breaks",
                                value: breaksToday,
                                color: .green
                            )
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(Color.white.opacity(0.06))
                            .overlay(
                                RoundedRectangle(cornerRadius: 24, style: .continuous)
                                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
                            )
                    )

                    // Secondary controls
                    HStack {
                        Spacer()
                        Button {
                            resetCurrentPhase()
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "arrow.counterclockwise")
                                    .font(.caption.weight(.semibold))
                                Text("Reset timer")
                                    .font(.caption.weight(.semibold))
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(
                                Capsule(style: .continuous)
                                    .fill(Color.white.opacity(0.08))
                            )
                            .foregroundColor(.white.opacity(0.8))
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 4)
                .padding(.bottom, 24)
                .frame(maxWidth: .infinity, alignment: .top)
            }
        }
        .onAppear {
            ensureStatsForToday()
            setInitialRemaining()
        }
        .onDisappear {
            invalidateTimer()
        }
    }

    // MARK: - Subviews

    func statTile(title: String, value: Int, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))
            Text("\(value)")
                .font(.title2.bold())
                .foregroundColor(.white)
            Capsule()
                .fill(color.opacity(0.6))
                .frame(height: 3)
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.04))
        )
    }

    // MARK: - Computed

    var totalDurationForPhase: TimeInterval {
        switch phase {
        case .work: return workDuration
        case .breakTime: return breakDuration
        }
    }

    var progress: CGFloat {
        guard totalDurationForPhase > 0 else { return 0 }
        let ratio = remaining / totalDurationForPhase
        return CGFloat(max(0, min(1, ratio)))
    }

    var formattedTime: String {
        let minutes = Int(remaining) / 60
        let seconds = Int(remaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    // MARK: - Timer control

    func toggleTimer() {
        if isRunning {
            pauseTimer()
        } else {
            startTimer()
        }
    }

    func startTimer() {
        ensureStatsForToday()
        isRunning = true
        invalidateTimer()

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            tick()
        }
    }

    func pauseTimer() {
        isRunning = false
        invalidateTimer()
    }

    func tick() {
        guard remaining > 0 else {
            completePhase()
            return
        }
        remaining -= 1
    }

    func invalidateTimer() {
        timer?.invalidate()
        timer = nil
    }

    func resetCurrentPhase() {
        pauseTimer()
        remaining = totalDurationForPhase
    }

    // MARK: - Phase completion & stats

    func completePhase() {
        pauseTimer()
        remaining = 0

        ensureStatsForToday()

        switch phase {
        case .work:
            workSessionsToday += 1
            phase = .breakTime
        case .breakTime:
            breaksToday += 1
            phase = .work
        }

        remaining = totalDurationForPhase
        startTimer()
    }

    func ensureStatsForToday() {
        if lastStatsDate != todayString {
            workSessionsToday = 0
            breaksToday = 0
            lastStatsDate = todayString
        }
    }

    func setInitialRemaining() {
        remaining = totalDurationForPhase
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}

