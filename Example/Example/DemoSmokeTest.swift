import UIKit
import WebKit

// In a Debug scheme, set SMOKE_ROUTE to a menu name (e.g. WKWebView).
// SMOKE_FIXTURE=1 loads the local test page. SMOKE_SKIP_PHOTOS=1 skips the Photos write.
// The app exports the callback image and log to its Documents directory.
enum DemoSmokeTest {
    private static let environment = ProcessInfo.processInfo.environment
    private static let route: String? = {
        #if DEBUG
        let routes = ["View", "ScrollView", "TableView", "CollectionView", "UIWebView", "WKWebView"]
        if let value = environment["SMOKE_ROUTE"], routes.contains(value) {
            return value
        }
        #endif
        return nil
    }()

    static var usesWebFixture: Bool { return route != nil && environment["SMOKE_FIXTURE"] == "1" }
    static var skipsPhotoLibrary: Bool { return route != nil && environment["SMOKE_SKIP_PHOTOS"] == "1" }

    static let html = """
    <!doctype html><meta name="viewport" content="width=device-width,initial-scale=1">
    <style>*{margin:0}section{height:800px}body{font:32px sans-serif}</style>
    <title>SwViewCapture fixture</title>
    <section style="background:#e94353">TOP</section>
    <section style="background:#2caa54">MIDDLE</section>
    <section style="background:#2361d9">BOTTOM</section>
    """

    private static var output: URL? {
        guard let route = route else { return nil }
        let name = route + (usesWebFixture ? "-fixture" : "")
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.appendingPathComponent(name)
    }

    private static var messages = [String]()

    private static func log(_ message: String) {
        guard let file = output?.appendingPathExtension("txt") else { return }
        messages.append(message)
        do {
            try messages.joined(separator: "\n").write(to: file, atomically: true, encoding: .utf8)
        } catch {
            NSLog("Demo smoke log: %@", error.localizedDescription)
        }
    }

    static func record(_ image: UIImage?) {
        guard let file = output?.appendingPathExtension("png") else { return }
        guard let image = image, let data = UIImagePNGRepresentation(image) else {
            log("No PNG returned")
            return
        }
        do {
            try data.write(to: file, options: .atomic)
            log("PNG saved: \(image.size), scale \(image.scale)")
        } catch {
            log("PNG export failed: \(error)")
        }
    }

    static func run(in navigation: UINavigationController) {
        guard let route = route, let file = output?.appendingPathExtension("png") else { return }
        if FileManager.default.fileExists(atPath: file.path) {
            do {
                try FileManager.default.removeItem(at: file)
            } catch {
                log("Could not clear the previous PNG: \(error)")
                return
            }
        }
        log("Launching \(route)")
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            guard let menu = navigation.topViewController as? STMenuDemoViewController,
                  let button = menu.view.subviews.compactMap({ $0 as? UIButton }).first(where: { $0.currentTitle == route + "示例" }) else {
                log("Menu button missing for \(route)")
                return
            }
            button.sendActions(for: .touchUpInside)
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                capture(in: navigation, attemptsRemaining: 16)
            }
        }
    }

    private static func capture(in navigation: UINavigationController, attemptsRemaining: Int) {
        guard let page = navigation.topViewController, let button = page.navigationItem.rightBarButtonItem,
              let action = button.action else {
            log("Capture button missing")
            return
        }

        let embeddedWebView = (page as? STScrollViewDemoController)?.scrollView?.subviews.compactMap { $0 as? WKWebView }.first
        let webView = (page as? STWKWebViewDemoController)?.webView ?? embeddedWebView
        let legacyWebView = (page as? STUIWebViewDemoController)?.webView
        if let height = webView?.scrollView.contentSize.height ?? legacyWebView?.scrollView.contentSize.height {
            let loading = webView?.isLoading ?? legacyWebView?.isLoading ?? false
            if loading || (usesWebFixture && height < 2400) {
                guard attemptsRemaining > 0 else {
                    log("Web page did not finish loading, content height \(height)")
                    return
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    capture(in: navigation, attemptsRemaining: attemptsRemaining - 1)
                }
                return
            }
            log("Web content height \(height)")
        }

        log("Capture \(type(of: page))")
        if !UIApplication.shared.sendAction(action, to: button.target, from: button, for: nil) {
            log("Capture action was not handled")
        }
    }
}
