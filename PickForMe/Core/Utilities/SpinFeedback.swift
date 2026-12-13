import UIKit
import AudioToolbox

/// Haptics and the optional spin sounds.
@MainActor
final class SpinFeedback {
    static let soundEnabledKey = "PickForMe.soundEnabled"

    private let impact = UIImpactFeedbackGenerator(style: .medium)
    private let notification = UINotificationFeedbackGenerator()
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: [Self.soundEnabledKey: true])
    }

    var isSoundEnabled: Bool {
        defaults.bool(forKey: Self.soundEnabledKey)
    }

    func prepare() {
        impact.prepare()
        notification.prepare()
    }

    func spinStarted() {
        impact.impactOccurred()
        if isSoundEnabled { AudioServicesPlaySystemSound(1104) } // short "tock"
    }

    func spinEnded() {
        notification.notificationOccurred(.success)
        if isSoundEnabled { AudioServicesPlaySystemSound(1025) } // short fanfare
    }
}
