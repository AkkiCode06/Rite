import ManagedSettings
import Foundation

public class ShieldActionExtension: ShieldActionDelegate {

    public override func handle(action: ShieldAction, for application: ApplicationToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        switch action {
        case .primaryButtonPressed:
            // Tell the system to launch our parent app (Rite) so the user can perform the ritual
            if #available(iOS 26.5, *) {
                completionHandler(.openParentalControlsApp)
            } else {
                completionHandler(.close)
            }
        case .secondaryButtonPressed:
            // Just close the shield / dismiss
            completionHandler(.close)
        default:
            completionHandler(.close)
        }
    }

    public override func handle(action: ShieldAction, for category: ActivityCategoryToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        switch action {
        case .primaryButtonPressed:
            if #available(iOS 26.5, *) {
                completionHandler(.openParentalControlsApp)
            } else {
                completionHandler(.close)
            }
        case .secondaryButtonPressed:
            completionHandler(.close)
        default:
            completionHandler(.close)
        }
    }
    
    public override func handle(action: ShieldAction, for webDomain: WebDomainToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        switch action {
        case .primaryButtonPressed:
            if #available(iOS 26.5, *) {
                completionHandler(.openParentalControlsApp)
            } else {
                completionHandler(.close)
            }
        case .secondaryButtonPressed:
            completionHandler(.close)
        default:
            completionHandler(.close)
        }
    }
}
