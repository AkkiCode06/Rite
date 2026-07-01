//
//  HapticsService.swift
//  Rite — CoreHaptics with Simulator stubs
//

import Foundation
import CoreHaptics

final class HapticsService {
    static let shared = HapticsService()

    private var engine: CHHapticEngine?

    private init() {
        #if !targetEnvironment(simulator)
        prepareEngine()
        #endif
    }

    private func prepareEngine() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            engine = try CHHapticEngine()
            engine?.isAutoShutdownEnabled = true
            try engine?.start()
        } catch {
            print("Haptics engine failed: \(error)")
        }
    }

    // MARK: - Public API

    /// Rich 3-pulse pattern on ritual completion
    func ritualComplete() {
        #if targetEnvironment(simulator)
        return // No haptics in simulator
        #else
        play(pattern: completionPattern())
        #endif
    }

    /// Gentle single pulse for session warning (5 min remaining)
    func sessionWarning() {
        #if targetEnvironment(simulator)
        return
        #else
        play(pattern: warningPattern())
        #endif
    }

    /// Soft thud for session end
    func sessionEnd() {
        #if targetEnvironment(simulator)
        return
        #else
        play(pattern: endPattern())
        #endif
    }

    // MARK: - Patterns

    private func completionPattern() -> CHHapticPattern? {
        let events: [CHHapticEvent] = [
            CHHapticEvent(eventType: .hapticTransient, parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.6),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.4)
            ], relativeTime: 0),
            CHHapticEvent(eventType: .hapticTransient, parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.8),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.6)
            ], relativeTime: 0.12),
            CHHapticEvent(eventType: .hapticTransient, parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.9)
            ], relativeTime: 0.26),
        ]
        return try? CHHapticPattern(events: events, parameters: [])
    }

    private func warningPattern() -> CHHapticPattern? {
        let event = CHHapticEvent(eventType: .hapticContinuous, parameters: [
            CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.3),
            CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.1)
        ], relativeTime: 0, duration: 0.4)
        return try? CHHapticPattern(events: [event], parameters: [])
    }

    private func endPattern() -> CHHapticPattern? {
        let event = CHHapticEvent(eventType: .hapticTransient, parameters: [
            CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.5),
            CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.2)
        ], relativeTime: 0)
        return try? CHHapticPattern(events: [event], parameters: [])
    }

    private func play(pattern: CHHapticPattern?) {
        guard let engine, let pattern else { return }
        do {
            if engine.currentTime == 0 {
                try engine.start()
            }
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            print("Haptics playback failed: \(error)")
        }
    }
}
