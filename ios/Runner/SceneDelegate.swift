import Flutter
import UIKit

/// App-switcher privacy cover (iOS side).
///
/// iOS snapshots the window when the scene resigns active, and
/// that snapshot is what the app switcher shows. A Flutter-side
/// cover can miss that snapshot if no frame renders in time, so
/// the cover is a native view added synchronously in
/// the will-deactivate notification and removed on becoming active again.
/// The Dart host (ZaraBubbleHost) renders the matching cover for
/// Android recents and as a second layer here; both show the
/// same plain branding, no log content.
///
/// Note: resign-active also fires for permission prompts and
/// incoming calls, so the cover sits behind those system sheets
/// briefly. That is the privacy-first trade-off, same as the
/// Dart cover.
class SceneDelegate: FlutterSceneDelegate {
  private var privacyCover: UIView?

  // Notification observers rather than delegate overrides: no
  // dependence on which lifecycle methods the Flutter base
  // class implements, and delivery is synchronous, so the cover
  // is in place before the app-switcher snapshot.
  override init() {
    super.init()
    let center = NotificationCenter.default
    center.addObserver(
      self, selector: #selector(sceneWillDeactivate(_:)),
      name: UIScene.willDeactivateNotification, object: nil)
    center.addObserver(
      self, selector: #selector(sceneWillDeactivate(_:)),
      name: UIScene.didEnterBackgroundNotification, object: nil)
    center.addObserver(
      self, selector: #selector(sceneDidActivate(_:)),
      name: UIScene.didActivateNotification, object: nil)
  }

  deinit {
    NotificationCenter.default.removeObserver(self)
  }

  @objc private func sceneWillDeactivate(_ notification: Notification) {
    guard let scene = notification.object as? UIScene else { return }
    showPrivacyCover(in: scene)
  }

  @objc private func sceneDidActivate(_ notification: Notification) {
    privacyCover?.removeFromSuperview()
    privacyCover = nil
  }

  private func showPrivacyCover(in scene: UIScene) {
    guard privacyCover == nil,
      let windowScene = scene as? UIWindowScene,
      let window = windowScene.windows.first(where: { $0.isKeyWindow })
        ?? windowScene.windows.first
    else { return }

    let cover = UIView(frame: window.bounds)
    cover.backgroundColor = .systemBackground
    cover.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    cover.isAccessibilityElement = false

    let label = UILabel()
    label.text = "Zebra Guardian"
    label.font = .preferredFont(forTextStyle: .title2)
    label.textColor = .label
    label.textAlignment = .center
    label.translatesAutoresizingMaskIntoConstraints = false
    cover.addSubview(label)
    NSLayoutConstraint.activate([
      label.centerXAnchor.constraint(equalTo: cover.centerXAnchor),
      label.centerYAnchor.constraint(equalTo: cover.centerYAnchor),
      label.leadingAnchor.constraint(
        greaterThanOrEqualTo: cover.leadingAnchor, constant: 24),
      label.trailingAnchor.constraint(
        lessThanOrEqualTo: cover.trailingAnchor, constant: -24),
    ])

    window.addSubview(cover)
    privacyCover = cover
  }
}
