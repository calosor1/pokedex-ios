import SwiftUI

struct RootView: View {
    @State private var hasStarted = false

    var body: some View {
        #if DEBUG
        if DebugLaunchView.argument("--screen") != nil {
            DebugLaunchView()
        } else {
            entry
        }
        #else
        entry
        #endif
    }

    @ViewBuilder private var entry: some View {
        if hasStarted {
            CatalogView()
        } else {
            LoginView { hasStarted = true }
        }
    }
}
