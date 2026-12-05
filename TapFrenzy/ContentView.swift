
import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {

                Spacer()

                // App Title
                VStack(spacing: 10) {
                    Text("TAP FRENZY")
                        .font(.system(size: 38, weight: .black))
                        .foregroundColor(.white)

                    Text("ARCADE CHALLENGE")
                        .font(.headline)
                        .tracking(3)
                        .foregroundColor(.cyan)
                }

                // Game Modes
                VStack(spacing: 20) {

                    NavigationLink(destination: TapFrenzyGameView()) {
                        gameCard(
                            title: "TAP FRENZY",
                            subtitle: "Test your tapping speed!",
                            icon: "hand.tap.fill",
                            color: .cyan
                        )
                    }

                    NavigationLink(destination: LightItUpView()) {
                        gameCard(
                            title: "LIGHT IT UP",
                            subtitle: "Hit the lights before they disappear!",
                            icon: "lightbulb.fill",
                            color: .orange
                        )
                    }
                    
                    NavigationLink(destination: QuizRushView()) {
                        gameCard(
                            title: "Quiz Rush",
                            subtitle: "choose the right answer!",
                            icon: "questionmark.square.fill",
                            color: .green
                        )
                    }
                }
                .padding(.horizontal, 25)

                Spacer()

                Text("CHOOSE YOUR GAME")
                    .font(.caption)
                    .tracking(2)
                    .foregroundColor(.gray)

                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                Color(red: 0.04, green: 0.06, blue: 0.15)
                    .ignoresSafeArea()
            )
            .toolbar(.hidden, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }

    // Reusable Game Card
    func gameCard(
        title: String,
        subtitle: String,
        icon: String,
        color: Color
    ) -> some View {
        HStack(spacing: 20) {
            Image(systemName: icon)
                .font(.system(size: 35))
                .foregroundColor(color)
                .frame(width: 55)

            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(.title3)
                    .fontWeight(.black)
                    .foregroundColor(.white)

                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(.white)
        }
        .padding(25)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.08))
        .cornerRadius(20)
    }
}

