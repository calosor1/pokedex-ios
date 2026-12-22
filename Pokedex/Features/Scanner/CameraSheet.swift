import SwiftUI

struct CameraSheet: View {
    let onScanned: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @State private var torchOn = false
    @State private var cameraDenied = false
    @State private var cameraError: String?

    var body: some View {
        ZStack {
            CameraPreview(torchOn: torchOn, active: scenePhase == .active, onScanned: onScanned,
                          onDenied: { cameraDenied = true }, onError: { cameraError = $0 })
                .ignoresSafeArea()
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(.white.opacity(0.9), lineWidth: 4)
                .frame(width: 260, height: 260)
                .allowsHitTesting(false)
            VStack {
                HStack {
                    Button { dismiss() } label: { Image(systemName: "xmark").padding(14) }
                        .accessibilityLabel("Close scanner")
                    Spacer()
                    Button { torchOn.toggle() } label: {
                        Image(systemName: torchOn ? "flashlight.on.fill" : "flashlight.off.fill").padding(14)
                    }
                    .accessibilityLabel(torchOn ? "Turn off flashlight" : "Turn on flashlight")
                }
                .buttonStyle(.bordered)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
                Spacer()
                Text("Place the QR code inside the frame")
                    .font(.headline).padding(14)
                    .background(.ultraThinMaterial, in: Capsule())
            }
            .padding()
            if cameraDenied || cameraError != nil {
                VStack(spacing: 16) {
                    Image(systemName: "camera.fill").font(.largeTitle)
                    Text(cameraDenied ? "Camera access denied" : "Camera unavailable").font(.title2.bold())
                    Text(cameraDenied ? "Allow camera access in Settings to scan QR codes." : cameraError ?? "")
                        .multilineTextAlignment(.center)
                    if cameraDenied {
                        Button("Open Settings") {
                            if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                        }
                    }
                    Button("Close") { dismiss() }.buttonStyle(.borderedProminent)
                }
                .padding(28)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(.regularMaterial)
            }
        }
    }
}

private struct CameraPreview: UIViewControllerRepresentable {
    let torchOn: Bool
    let active: Bool
    let onScanned: (String) -> Void
    let onDenied: () -> Void
    let onError: (String) -> Void

    func makeUIViewController(context: Context) -> CameraViewController {
        let controller = CameraViewController()
        controller.onScanned = onScanned
        controller.onDenied = onDenied
        controller.onError = onError
        return controller
    }

    func updateUIViewController(_ controller: CameraViewController, context: Context) {
        controller.setActive(active)
        controller.setTorch(torchOn)
    }
}
