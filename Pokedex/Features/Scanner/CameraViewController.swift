import UIKit
import AVFoundation

final class CameraViewController: UIViewController {
    var onScanned: ((String) -> Void)?
    var onDenied: (() -> Void)?
    var onError: ((String) -> Void)?

    private let session = AVCaptureSession()
    private let sessionQueue = DispatchQueue(label: "com.calosor1.pokedex.camera")
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var camera: AVCaptureDevice?
    private var configured = false
    private var visible = false
    private var active = true
    private var didScan = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: configure()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    guard let self else { return }
                    if granted { self.configure() } else { self.onDenied?() }
                }
            }
        case .denied, .restricted: onDenied?()
        @unknown default: onError?("Camera permission is unavailable.")
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        visible = true
        didScan = false
        updateSession()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        visible = false
        updateSession()
    }

    func setActive(_ active: Bool) {
        self.active = active
        updateSession()
    }

    func setTorch(_ enabled: Bool) {
        guard let camera, camera.hasTorch else { return }
        do {
            try camera.lockForConfiguration()
            camera.torchMode = enabled && visible && active ? .on : .off
            camera.unlockForConfiguration()
        } catch {
            onError?("The flashlight is unavailable.")
        }
    }

    private func configure() {
        guard !configured else { return }
        session.beginConfiguration()
        defer {
            session.commitConfiguration()
            if configured { updateSession() }
        }
        session.sessionPreset = .high
        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: camera), session.canAddInput(input) else {
            onError?("No camera is available. Use an iPhone to scan a QR code.")
            return
        }
        let output = AVCaptureMetadataOutput()
        guard session.canAddOutput(output) else {
            onError?("Unable to configure the scanner.")
            return
        }
        session.addInput(input)
        session.addOutput(output)
        output.setMetadataObjectsDelegate(self, queue: .main)
        output.metadataObjectTypes = [.qr]
        self.camera = camera
        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        view.layer.insertSublayer(layer, at: 0)
        previewLayer = layer
        configured = true
    }

    private func updateSession() {
        let shouldRun = configured && visible && active && !didScan
        let session = session
        sessionQueue.async {
            if shouldRun && !session.isRunning { session.startRunning() }
            else if !shouldRun && session.isRunning { session.stopRunning() }
        }
        if !shouldRun { setTorch(false) }
    }
}

extension CameraViewController: AVCaptureMetadataOutputObjectsDelegate {
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput objects: [AVMetadataObject],
                        from connection: AVCaptureConnection) {
        guard !didScan, visible, active else { return }
        guard let value = objects.compactMap({ $0 as? AVMetadataMachineReadableCodeObject })
            .first(where: { $0.type == .qr && !($0.stringValue ?? "").isEmpty })?.stringValue else { return }
        didScan = true
        updateSession()
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        onScanned?(value)
    }
}
