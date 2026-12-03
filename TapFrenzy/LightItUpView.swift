
import SwiftUI
import Combine

// MARK: - Card Model

struct GameCard: Identifiable {
    let id = UUID()
    var isLit = false
}

// MARK: - Game Levels

enum GameLevel {
    case l1, l2, l3, l4

    var cardCount: Int {
        switch self {
        case .l1: return 3
        case .l2: return 4
        case .l3: return 6
        case .l4: return 9
        }
    }

    var columns: Int {
        switch self {
        case .l1: return 3
        case .l2, .l3: return 2
        case .l4: return 3
        }
    }

    var litWindow: Double {
        switch self {
        case .l1: return 1.5
        case .l2: return 1.2
        case .l3: return 1.0
        case .l4: return 0.8
        }
    }

    var title: String {
        switch self {
        case .l1: return "L1"
        case .l2: return "L2"
        case .l3: return "L3"
        case .l4: return "L4"
        }
    }

    // Different colour for each level
    var color: Color {
        switch self {
        case .l1: return .green
        case .l2: return .blue
        case .l3: return .purple
        case .l4: return .orange
        }
    }

    static func level(for time: Int) -> GameLevel {
        switch time {
        case 0..<15: return .l1
        case 15..<30: return .l2
        case 30..<45: return .l3
        default: return .l4
        }
    }
}

// MARK: - Light It Up Game

struct LightItUpView: View {

    // MARK: - Game Cards

    @State private var cards = [
        GameCard(),
        GameCard(),
        GameCard()
    ]

    // MARK: - Timer Settings

    @State private var litWindow: Double = 1.5
    @State private var currentLitCard: UUID?

    @State private var elapsedTime = 0
    @State private var currentLevel: GameLevel = .l1
    @State private var gameEnded = false

    // MARK: - Score, Lives and Feedback

    @State private var score = 0
    @State private var lives = 3

    @AppStorage("lightItUpHighScore") private var highScore = 0

    @State private var feedbackColor: Color = .clear
    @State private var feedbackCardID: UUID?

    // Level-up overlay
    @State private var showLevelUp = false

    // MARK: - Timer Publishers

    private let gameTimer = Timer.publish(
        every: 1,
        on: .main,
        in: .common
    ).autoconnect()

    private let lightingTimer = Timer.publish(
        every: 0.1,
        on: .main,
        in: .common
    ).autoconnect()

    @State private var nextLightingTime = Date()

    // MARK: - Main View

    var body: some View {

        ZStack {

            VStack(spacing: 25) {

                // Game Title

                Text("LIGHT IT UP")
                    .font(.largeTitle)
                    .fontWeight(.black)
                    .foregroundColor(.white)

                if gameEnded {

                    // MARK: - Game Over Screen

                    Spacer()

                    Text("GAME OVER")
                        .font(.largeTitle)
                        .fontWeight(.black)
                        .foregroundColor(.yellow)

                    Text(lives == 0 ? "OUT OF LIVES!" : "TIME UP!")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    // Final Score

                    VStack(spacing: 10) {

                        Text("FINAL SCORE")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.7))

                        Text("\(score)")
                            .font(.system(size: 55, weight: .black))
                            .foregroundColor(.white)

                        Text("HIGH SCORE: \(highScore)")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.yellow)
                    }

                    // Play Again Button

                    Button {
                        restartGame()
                    } label: {
                        Text("PLAY AGAIN")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(15)
                    }
                    .padding(.horizontal, 30)

                    Spacer()

                } else {

                    // MARK: - Active Game Screen

                    // Score Display

                    Text("SCORE: \(score)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    // High Score Display

                    Text("HIGH SCORE: \(highScore)")
                        .font(.headline)
                        .foregroundColor(.yellow)

                    // Lives Display

                    HStack(spacing: 12) {
                        ForEach(0..<3, id: \.self) { index in
                            Image(systemName: "heart.fill")
                                .font(.title2)
                                .foregroundColor(
                                    index < lives ? .red : .gray.opacity(0.4)
                                )
                        }
                    }

                    // Level and Time Display

                    HStack {

                        Text("LEVEL: \(currentLevel.title)")
                            .foregroundColor(currentLevel.color)

                        Spacer()

                        Text("TIME: \(60 - elapsedTime)")
                            .foregroundColor(.white)
                    }
                    .font(.headline)

                    // Dynamic Card Grid

                    LazyVGrid(
                        columns: Array(
                            repeating: GridItem(.flexible(), spacing: 15),
                            count: currentLevel.columns
                        ),
                        spacing: 15
                    ) {

                        ForEach(cards) { card in

                            RoundedRectangle(cornerRadius: 15)
                                .fill(
                                    card.id == feedbackCardID
                                    ? feedbackColor
                                    : (card.isLit
                                       ? currentLevel.color
                                       : Color.gray.opacity(0.3))
                                )
                                .frame(height: 100)
                                .shadow(
                                    color: card.isLit
                                    ? currentLevel.color.opacity(0.8)
                                    : .clear,
                                    radius: card.isLit ? 18 : 0
                                )
                                .animation(
                                    .easeInOut(duration: 0.2),
                                    value: feedbackColor
                                )
                                .onTapGesture {
                                    handleCardTap(card)
                                }
                        }
                    }
                    .padding()

                    Spacer()
                }
            }
            .padding(.vertical)

            // MARK: - Level Up Flash

            if showLevelUp && !gameEnded {

                Text("LEVEL \(currentLevel.title.dropFirst())!")
                    .font(.system(size: 38, weight: .black))
                    .foregroundColor(.white)
                    .padding(.horizontal, 35)
                    .padding(.vertical, 20)
                    .background(currentLevel.color)
                    .cornerRadius(20)
                    .shadow(
                        color: currentLevel.color.opacity(0.8),
                        radius: 25
                    )
                    .transition(.scale.combined(with: .opacity))
                    .zIndex(1)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            Color(red: 0.04, green: 0.06, blue: 0.15)
                .ignoresSafeArea()
        )

        // Random Lighting Timer

        .onReceive(lightingTimer) { _ in

            guard !gameEnded else { return }

            if Date() >= nextLightingTime {
                lightRandomCard()
            }
        }

        // 60-Second Game Timer

        .onReceive(gameTimer) { _ in
            updateGameTime()
        }
    }

    // MARK: - Light Random Card

    func lightRandomCard() {

        guard !gameEnded else { return }

        // Handle a missed card before lighting another one

        if let previousID = currentLitCard,
           let index = cards.firstIndex(where: { $0.id == previousID }),
           cards[index].isLit {

            lives -= 1
            cards[index].isLit = false
            currentLitCard = nil

            feedbackColor = .red
            feedbackCardID = previousID

            if lives <= 0 {
                finishGame()
                return
            }
        }

        guard let randomIndex = cards.indices.randomElement() else {
            return
        }

        // Turn off previous cards

        for index in cards.indices {
            cards[index].isLit = false
        }

        // Light up a random card

        cards[randomIndex].isLit = true

        let selectedCardID = cards[randomIndex].id
        currentLitCard = selectedCardID

        // Schedule the next card

        nextLightingTime = Date().addingTimeInterval(litWindow)
    }

    // MARK: - Handle Card Tap

    func handleCardTap(_ card: GameCard) {

        guard !gameEnded else { return }

        if card.isLit {

            // Correct tap

            score += 1
            feedbackColor = .green

            if let index = cards.firstIndex(where: { $0.id == card.id }) {
                cards[index].isLit = false
            }

            currentLitCard = nil

        } else {

            // Wrong tap - lose one life

            lives -= 1
            feedbackColor = .red

            if lives <= 0 {
                finishGame()
            }
        }

        feedbackCardID = card.id

        // Reset feedback after a short delay

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {

            if feedbackCardID == card.id {
                feedbackColor = .clear
                feedbackCardID = nil
            }
        }
    }

    // MARK: - Update Game Time and Level

    func updateGameTime() {

        guard !gameEnded else { return }

        elapsedTime += 1

        // End game after 60 seconds

        if elapsedTime >= 60 {
            elapsedTime = 60
            finishGame()
            return
        }

        // Check for level change

        let newLevel = GameLevel.level(for: elapsedTime)

        if newLevel != currentLevel {

            currentLevel = newLevel
            litWindow = newLevel.litWindow

            // Create cards for the new level

            cards = (0..<newLevel.cardCount).map { _ in
                GameCard()
            }

            currentLitCard = nil
            nextLightingTime = Date().addingTimeInterval(litWindow)

            // Show level-up flash

            withAnimation(.spring(response: 0.3)) {
                showLevelUp = true
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {

                if currentLevel == newLevel {
                    withAnimation {
                        showLevelUp = false
                    }
                }
            }
        }
    }

    // MARK: - Finish Game

    func finishGame() {

        guard !gameEnded else { return }

        highScore = max(highScore, score)
        gameEnded = true
        currentLitCard = nil
        showLevelUp = false

        for index in cards.indices {
            cards[index].isLit = false
        }
    }

    // MARK: - Restart Game

    func restartGame() {

        // Reset score, lives and timer

        score = 0
        lives = 3
        elapsedTime = 0

        // Return to Level 1

        currentLevel = .l1
        litWindow = 1.5

        // Create three new cards

        cards = [
            GameCard(),
            GameCard(),
            GameCard()
        ]

        // Reset game states

        currentLitCard = nil
        feedbackColor = .clear
        feedbackCardID = nil
        showLevelUp = false
        gameEnded = false

        // Start lighting again

        nextLightingTime = Date().addingTimeInterval(0.5)
    }
}

