import ManagedSettings
import ManagedSettingsUI
import UIKit

public class ShieldConfigurationExtension: ShieldConfigurationDataSource {

    public override func configuration(shielding application: Application) -> ShieldConfiguration {
        return riteShieldConfiguration(appName: application.localizedDisplayName ?? "this app")
    }

    public override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        return riteShieldConfiguration(appName: application.localizedDisplayName ?? "this app")
    }

    public override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        return riteShieldConfiguration(appName: webDomain.domain ?? "this website")
    }

    public override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
        return riteShieldConfiguration(appName: webDomain.domain ?? "this website")
    }

    private func riteShieldConfiguration(appName: String) -> ShieldConfiguration {
        let defaults = UserDefaults(suiteName: "group.com.rite.shared")!
        let streakDays = defaults.integer(forKey: "streakDays")
        let ritesToday = defaults.integer(forKey: "ritesToday")

        // Background — deep forest green
        let backgroundColor = UIColor(red: 0.08, green: 0.18, blue: 0.12, alpha: 1.0)

        // Icon — circle dotted symbol
        let iconConfig = UIImage.SymbolConfiguration(pointSize: 44, weight: .thin)
        let icon = UIImage(systemName: "circle.dotted", withConfiguration: iconConfig)?
            .withTintColor(UIColor(white: 1, alpha: 0.25), renderingMode: .alwaysOriginal)

        return ShieldConfiguration(
            backgroundBlurStyle: nil,
            backgroundColor: backgroundColor,
            icon: icon,
            title: ShieldConfiguration.Label(
                text: "◈ Rite",
                color: UIColor(white: 1, alpha: 0.9)
            ),
            subtitle: ShieldConfiguration.Label(
                text: "Complete your rite to open \(appName)",
                color: UIColor(white: 1, alpha: 0.55)
            ),
            primaryButtonLabel: ShieldConfiguration.Label(
                text: "Begin ritual",
                color: .white
            ),
            primaryButtonBackgroundColor: UIColor(red: 0.12, green: 0.55, blue: 0.38, alpha: 1.0),
            secondaryButtonLabel: ShieldConfiguration.Label(
                text: "\(streakDays) day streak · \(ritesToday) rites today",
                color: UIColor(white: 1, alpha: 0.35)
            )
        )
    }
}
