import SwiftUI

struct RootView: View {
    @State private var hasStarted = false

    var body: some View {
        if hasStarted { CatalogView() }
        else { LoginView { hasStarted = true } }
    }
}
