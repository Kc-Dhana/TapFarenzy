
import SwiftUI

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

    var body: some View {
        VStack(spacing: 25) {

            // Game Title
            Text("LIGHT IT UP")
                .font(.largeTitle)
                .fontWeight(.black)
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
                        .fill(card.isLit ? Color.yellow : Color.gray.opacity(0.3))
                        .frame(height: 100)
                }
            }
            .padding()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            Color(red: 0.04, green: 0.06, blue: 0.15)
                .ignoresSafeArea()
        )
    }
}

