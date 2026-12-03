
import SwiftUI
import Combine

// MARK: - Card Model
struct GameCard: Identifiable {
    let id = UUID()
    var isLit = false
}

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

    // MARK: - Score and Feedback
    @State private var score = 0
    @State private var feedbackColor: Color = .clear
    @State private var feedbackCardID: UUID?

    var body: some View {
        VStack(spacing: 25) {

            // Game Title
            Text("LIGHT IT UP")
                .font(.largeTitle)
                .fontWeight(.black)
                .foregroundColor(.white)

            // Score Display
            Text("SCORE: \(score)")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)

            // Three-column card grid
            LazyVGrid(
                columns: Array(
                    repeating: GridItem(.flexible(), spacing: 15),
                    count: 3
                ),
                spacing: 15
            ) {
                ForEach(cards) { card in
                    RoundedRectangle(cornerRadius: 15)
                        .fill(
                            card.id == feedbackCardID ? feedbackColor :
                            (card.isLit ? Color.yellow : Color.gray.opacity(0.3))
                        )
                        .animation(.easeInOut(duration: 0.2), value: feedbackColor)
                        .frame(height: 100)
                        .onTapGesture {
                            handleCardTap(card)
                        }
                }
            }
            .padding()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            Color(red: 0.04, green: 0.06, blue: 0.15)
                .ignoresSafeArea()
        )

        // Random lighting timer
        .onReceive(
            Timer.publish(every: litWindow, on: .main, in: .common).autoconnect()
        ) { _ in
            lightRandomCard()
        }
    }

    // MARK: - Light Random Card
    func lightRandomCard() {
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

        // Handle missed cards
        DispatchQueue.main.asyncAfter(deadline: .now() + litWindow) {
            if let index = cards.firstIndex(where: { $0.id == selectedCardID }),
               cards[index].isLit {

                // Missed card penalty
                score = max(0, score - 1)
                cards[index].isLit = false
                currentLitCard = nil

                // Red feedback
                feedbackColor = .red
                feedbackCardID = selectedCardID

                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    if feedbackCardID == selectedCardID {
                        feedbackColor = .clear
                        feedbackCardID = nil
                    }
                }
            }
        }
    }

    // MARK: - Handle Card Tap
    func handleCardTap(_ card: GameCard) {

        if card.isLit {
            // Correct tap
            score += 1
            feedbackColor = .green

            if let index = cards.firstIndex(where: { $0.id == card.id }) {
                cards[index].isLit = false
            }

            currentLitCard = nil

        } else {
            // Wrong tap
            score = max(0, score - 1)
            feedbackColor = .red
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
}

