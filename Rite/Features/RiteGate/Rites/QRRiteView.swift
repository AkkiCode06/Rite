//
//  QRRiteView.swift
//  Rite — Scan a deliberate QR code to unlock
//  Simulator: shows a "Simulate scan" button since camera isn't available
//

import SwiftUI
import AVFoundation

struct QRRiteView: View {
    var onComplete: () -> Void

    @State private var appeared = false

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 8) {
                Text("QR Rite")
                    .ritualHeadline(size: 32)
                Text("Scan the QR code you placed somewhere\ndeliberate — a drawer, a shelf, a door.")
                    .riteLabel(size: 15, color: .riteMuted)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 36)
            .opacity(appeared ? 1 : 0)

            // Camera / simulator view
            #if targetEnvironment(simulator)
            SimulatorQRPlaceholder(onComplete: onComplete)
                .opacity(appeared ? 1 : 0)
                .animation(.riteReveal.delay(0.15), value: appeared)
            #else
            QRScannerView(onQRDetected: { _ in onComplete() })
                .frame(height: 280)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Color.riteAmber.opacity(0.4), lineWidth: 1.5)
                )
                .padding(.horizontal, 24)
                .opacity(appeared ? 1 : 0)
                .animation(.riteReveal.delay(0.15), value: appeared)
            #endif
        }
        .onAppear {
            withAnimation(.easeIn(duration: 0.4)) { appeared = true }
        }
    }
}

// MARK: - Simulator Placeholder

private struct SimulatorQRPlaceholder: View {
    var onComplete: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color.riteSurface)
                    .frame(height: 220)

                VStack(spacing: 12) {
                    Image(systemName: "qrcode.viewfinder")
                        .font(.system(size: 56, weight: .thin))
                        .foregroundStyle(Color.riteMuted)
                    Text("Camera unavailable in Simulator")
                        .riteLabel(size: 13, color: .riteMuted)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(.horizontal, 24)

            Button(action: onComplete) {
                Text("Simulate QR scan")
                    .font(.riteLabel(16, weight: .semibold))
                    .foregroundStyle(Color.riteForest)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(Capsule().fill(LinearGradient.riteAmberGlow))
            }
            .padding(.horizontal, 32)
        }
    }
}

// MARK: - Real QR Scanner (device only)

#if !targetEnvironment(simulator)
struct QRScannerView: UIViewRepresentable {
    var onQRDetected: (String) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onQRDetected: onQRDetected)
    }

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .black

        let session = AVCaptureSession()
        guard let device = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: device)
        else { return view }

        session.addInput(input)

        let output = AVCaptureMetadataOutput()
        session.addOutput(output)
        output.setMetadataObjectsDelegate(context.coordinator, queue: .main)
        output.metadataObjectTypes = [.qr]

        context.coordinator.session = session

        let preview = AVCaptureVideoPreviewLayer(session: session)
        preview.videoGravity = .resizeAspectFill
        preview.frame = view.bounds
        view.layer.addSublayer(preview)
        context.coordinator.previewLayer = preview

        Task.detached { session.startRunning() }
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        context.coordinator.previewLayer?.frame = uiView.bounds
    }

    class Coordinator: NSObject, AVCaptureMetadataOutputObjectsDelegate {
        var onQRDetected: (String) -> Void
        var session: AVCaptureSession?
        var previewLayer: AVCaptureVideoPreviewLayer?
        var hasDetected = false

        init(onQRDetected: @escaping (String) -> Void) {
            self.onQRDetected = onQRDetected
        }

        func metadataOutput(_ output: AVCaptureMetadataOutput,
                            didOutput metadataObjects: [AVMetadataObject],
                            from connection: AVCaptureConnection) {
            guard !hasDetected,
                  let obj = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
                  let value = obj.stringValue else { return }
            hasDetected = true
            session?.stopRunning()
            onQRDetected(value)
        }
    }
}
#endif

#Preview {
    ZStack {
        Color.riteForest.ignoresSafeArea()
        QRRiteView(onComplete: {})
    }
}
