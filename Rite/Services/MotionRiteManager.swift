import Foundation
import CoreMotion
import SwiftUI

public class MotionRiteManager: ObservableObject {
    public static let shared = MotionRiteManager()
    
    private let motionManager = CMMotionManager()
    private let pedometer = CMPedometer()
    
    @Published public var stillnessProgress: Double = 0.0
    @Published public var stepCount: Int = 0
    @Published public var isFailed: Bool = false
    @Published public var message: String = ""
    @Published public var isFaceDown: Bool = false

    private var lastX: Double?
    private var lastY: Double?
    private var lastZ: Double?

    private var stillnessTimer: Timer?
    private var targetDuration: Double = 10.0
    private var elapsedSeconds: Double = 0.0
    private var motionDetected = false
    private var requireFaceDown = false

    private init() {}

    // Breath & Cold rites - Phone must stay still on flat surface or held super still
    public func startStillnessMonitoring(duration: Double, requireFaceDown: Bool = false, onComplete: @escaping () -> Void) {
        stopMonitoring()
        
        targetDuration = duration
        elapsedSeconds = 0.0
        stillnessProgress = 0.0
        isFailed = false
        motionDetected = false
        self.requireFaceDown = requireFaceDown
        self.isFaceDown = false
        message = requireFaceDown ? "Place your phone face-down..." : "Hold your phone perfectly still..."

        guard motionManager.isAccelerometerAvailable else {
            // Simulator fallback
            simulateStillness(duration: duration, requireFaceDown: requireFaceDown, onComplete: onComplete)
            return
        }

        self.lastX = nil
        self.lastY = nil
        self.lastZ = nil

        motionManager.accelerometerUpdateInterval = 0.1
        motionManager.startAccelerometerUpdates(to: .main) { [weak self] data, error in
            guard let self = self, let data = data else { return }
            
            // Face-down detection (z > 0.8)
            let faceDown = data.acceleration.z > 0.8
            if faceDown != self.isFaceDown {
                self.isFaceDown = faceDown
            }
            
            // Calculate movement delta
            let currentX = data.acceleration.x
            let currentY = data.acceleration.y
            let currentZ = data.acceleration.z
            
            if let lastX = self.lastX, let lastY = self.lastY, let lastZ = self.lastZ {
                let deltaX = currentX - lastX
                let deltaY = currentY - lastY
                let deltaZ = currentZ - lastZ
                let magnitude = sqrt(deltaX * deltaX + deltaY * deltaY + deltaZ * deltaZ)
                
                // Sensitivity threshold
                if magnitude > 0.05 {
                    self.motionDetected = true
                    self.elapsedSeconds = 0.0 // reset progress on motion!
                    self.stillnessProgress = 0.0
                    self.message = "Motion detected! Keep it still..."
                }
            }
            
            self.lastX = currentX
            self.lastY = currentY
            self.lastZ = currentZ
        }

        stillnessTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            if self.requireFaceDown && !self.isFaceDown {
                self.elapsedSeconds = 0.0 // Reset progress when not face down
                self.stillnessProgress = 0.0
                self.message = "Waiting for face-down..."
                return
            }
            
            self.elapsedSeconds += 0.1
            self.stillnessProgress = min(1.0, self.elapsedSeconds / self.targetDuration)
            
            if self.stillnessProgress >= 1.0 {
                self.stopMonitoring()
                self.message = "Ritual completed."
                onComplete()
            } else if !self.motionDetected {
                self.message = self.requireFaceDown ? "Keeping still face-down..." : "Keep holding still..."
            } else {
                self.motionDetected = false // allow progress to resume if kept still
            }
        }
    }

    private func simulateStillness(duration: Double, requireFaceDown: Bool, onComplete: @escaping () -> Void) {
        if requireFaceDown {
            // After 1 second, simulate that the user placed the phone face down
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                self?.isFaceDown = true
            }
        }
        
        stillnessTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            if requireFaceDown && !self.isFaceDown {
                self.message = "Waiting for face-down (Simulated)..."
                return
            }
            
            self.elapsedSeconds += 0.1
            self.stillnessProgress = min(1.0, self.elapsedSeconds / duration)
            self.message = requireFaceDown ? "Simulating face-down stillness..." : "Simulating stillness..."
            if self.stillnessProgress >= 1.0 {
                self.stopMonitoring()
                onComplete()
            }
        }
    }

    // Step rite - Walk 20 steps
    public func startStepMonitoring(targetSteps: Int, onComplete: @escaping () -> Void) {
        stopMonitoring()
        stepCount = 0
        isFailed = false
        message = "Walk \(targetSteps) steps to unlock..."

        guard CMPedometer.isStepCountingAvailable() else {
            // Simulator fallback
            simulateSteps(targetSteps: targetSteps, onComplete: onComplete)
            return
        }

        let now = Date()
        pedometer.startUpdates(from: now) { [weak self] data, error in
            guard let self = self, let data = data else { return }
            DispatchQueue.main.async {
                self.stepCount = data.numberOfSteps.intValue
                self.stillnessProgress = min(1.0, Double(self.stepCount) / Double(targetSteps))
                self.message = "\(self.stepCount) / \(targetSteps) steps walked"
                
                if self.stepCount >= targetSteps {
                    self.stopMonitoring()
                    onComplete()
                }
            }
        }
    }

    private func simulateSteps(targetSteps: Int, onComplete: @escaping () -> Void) {
        stillnessTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.stepCount += 1
            self.stillnessProgress = min(1.0, Double(self.stepCount) / Double(targetSteps))
            self.message = "\(self.stepCount) / \(targetSteps) steps walked (Simulated)"
            
            if self.stepCount >= targetSteps {
                self.stopMonitoring()
                onComplete()
            }
        }
    }

    public func stopMonitoring() {
        stillnessTimer?.invalidate()
        stillnessTimer = nil
        motionManager.stopAccelerometerUpdates()
        pedometer.stopUpdates()
        self.isFaceDown = false
        self.lastX = nil
        self.lastY = nil
        self.lastZ = nil
    }
}
