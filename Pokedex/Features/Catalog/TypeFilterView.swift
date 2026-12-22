import SwiftUI

struct TypeFilterView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedTypes: Set<PokemonType>
    @State private var draft: Set<PokemonType>
    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    init(selectedTypes: Binding<Set<PokemonType>>) {
        _selectedTypes = selectedTypes
        _draft = State(initialValue: selectedTypes.wrappedValue)
    }

    var body: some View {
        NavigationStack {
            VStack {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 15) {
                        ForEach(PokemonType.allCases) { type in
                            Button {
                                if draft.contains(type) { draft.remove(type) }
                                else { draft.insert(type) }
                            } label: {
                                HStack(spacing: 8) {
                                    Image(type.rawValue).resizable().scaledToFit().frame(width: 20, height: 20)
                                    Text(type.name).bold()
                                }
                                .foregroundStyle(.white)
                                .padding(.vertical, 12)
                                .frame(maxWidth: .infinity)
                                .background(type.color)
                                .opacity(draft.contains(type) ? 1 : 0.55)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(draft.contains(type) ? .isSelected : [])
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 30)
                }
                Spacer()
                Button {
                    selectedTypes = draft
                    dismiss()
                } label: {
                    Text("Save").font(.headline).foregroundStyle(.white)
                        .frame(maxWidth: .infinity).padding(.vertical, 20)
                        .background(.red, in: RoundedRectangle(cornerRadius: 15))
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
            .navigationTitle("Filter by type")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "arrowshape.left.fill").font(.headline).foregroundStyle(.black) }
                        .accessibilityLabel("Cancel")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { draft.removeAll() } label: { Image(systemName: "arrow.clockwise").foregroundStyle(.black) }
                        .accessibilityLabel("Reset filters")
                }
            }
        }
    }
}
