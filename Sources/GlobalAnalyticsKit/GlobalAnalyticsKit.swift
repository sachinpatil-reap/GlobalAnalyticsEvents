import Foundation
import FirebaseAnalytics

public final class GlobalAnalytics {

    public static let shared = GlobalAnalytics()
    
    private init() {}

    public func configure() {
        FirebaseApp.configure()
        print("✅ GlobalAnalytics Configured")
    }

    public func logEvent(_ name: String,
                         parameters: [String: Any]? = nil) {
        Analytics.logEvent(name, parameters: parameters)
    }

    public func logScreen(name: String) {
        Analytics.logEvent(AnalyticsEventScreenView, parameters: [
            AnalyticsParameterScreenName: name
        ])
    }
}

import UIKit

final class AppLifecycleObserver {

    init() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appDidBecomeActive),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
    }

    @objc private func appDidBecomeActive() {
        GlobalAnalytics.shared.logEvent("app_open")
    }
}

import SwiftUI

public struct AutoTrackScreen: ViewModifier {
    let screenName: String

    public func body(content: Content) -> some View {
        content
            .onAppear {
                GlobalAnalytics.shared.logScreen(name: screenName)
            }
    }
}

public extension View {
    func autoTrack(_ name: String) -> some View {
        self.modifier(AutoTrackScreen(screenName: name))
    }
}


import UIKit

extension UIViewController {

    static func swizzleViewDidAppear() {
        let original = class_getInstanceMethod(
            UIViewController.self,
            #selector(viewDidAppear(_:))
        )
        
        let swizzled = class_getInstanceMethod(
            UIViewController.self,
            #selector(swizzled_viewDidAppear(_:))
        )
        
        method_exchangeImplementations(original!, swizzled!)
    }

    @objc func swizzled_viewDidAppear(_ animated: Bool) {
        self.swizzled_viewDidAppear(animated)
        
        let screenName = String(describing: type(of: self))
        GlobalAnalytics.shared.logScreen(name: screenName)
    }
}

public struct AnalyticsButton<Label: View>: View {
    let title: String
    let action: () -> Void
    let label: () -> Label

    public var body: some View {
        Button(action: {
            GlobalAnalytics.shared.logEvent("button_click", parameters: [
                "button_name": title
            ])
            action()
        }) {
            label()
        }
    }
}
