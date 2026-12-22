import SwiftUI

struct AboutTab: View {
    let detail: PokemonDetail

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(detail.description).foregroundStyle(.gray).font(.body)
            Text("Pokédex data").font(.headline).foregroundStyle(.red)
            row("Species", detail.species)
            row("Height", detail.heightLabel)
            row("Weight", detail.weightLabel)
            HStack(alignment: .top, spacing: 12) {
                Text("Weaknesses").bold().frame(width: 100, alignment: .leading).lineLimit(1)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 28), spacing: 8)], alignment: .leading, spacing: 8) {
                    ForEach(detail.defenses.filter { $0.multiplier > 1 }, id: \.type) { defense in
                        Image(defense.type.rawValue).resizable().scaledToFit().frame(width: 28, height: 28)
                            .accessibilityLabel(defense.type.name)
                    }
                }
            }
        }
        .padding()
        .padding(.horizontal)
        .padding(.bottom, 20)
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).bold().frame(width: 80, alignment: .leading)
            Text(value).foregroundStyle(.gray)
        }
    }
}
