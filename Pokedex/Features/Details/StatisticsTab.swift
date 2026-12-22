import SwiftUI

struct StatisticsTab: View {
    let detail: PokemonDetail

    private var stats: [(String, Int)] {
        [("HP", detail.stats.hp), ("Attack", detail.stats.attack), ("Defense", detail.stats.defense),
         ("Sp. Atk", detail.stats.specialAttack), ("Sp. Def", detail.stats.specialDefense), ("Speed", detail.stats.speed)]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Base stats").font(.headline).foregroundStyle(.orange)
                .padding(.top, 30).padding(.bottom, 10)
            ForEach(stats, id: \.0) { name, value in
                HStack(spacing: 12) {
                    Text(name).frame(width: 70, alignment: .leading).bold()
                    Text("\(value)").frame(width: 30, alignment: .trailing).foregroundStyle(.gray)
                    ProgressView(value: Double(min(value, 150)), total: 150)
                        .tint(.orange).frame(height: 5)
                        .background(Color(.systemGray6))
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(name): \(value)")
            }
            Text("Type defenses").font(.headline).foregroundStyle(.orange).padding(.top)
            Text("The effectiveness of each type against \(detail.pokemon.name)").padding(.bottom, 15)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 44), spacing: 12)], spacing: 12) {
                ForEach(detail.defenses, id: \.type) { defense in
                    VStack(spacing: 5) {
                        Image(defense.type.rawValue).resizable().scaledToFit().frame(width: 20, height: 20)
                        Text(multiplierLabel(defense.multiplier)).font(.caption).foregroundStyle(.gray)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(defense.type.name): \(defense.multiplier.formatted()) times damage")
                }
            }
        }
        .padding()
    }

    private func multiplierLabel(_ value: Double) -> String {
        if value == 0.5 { return "½" }
        if value == 0.25 { return "¼" }
        return String(Int(value))
    }
}
