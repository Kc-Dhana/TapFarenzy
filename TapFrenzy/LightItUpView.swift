import SwiftUI

struct GameCard: Identifiable {
    let id = UUID()
    var isLit = false
}

struct LightItUpView: View {
    var body: some View {
        Text("Light It Up - Coming Soon!")
    }
}
