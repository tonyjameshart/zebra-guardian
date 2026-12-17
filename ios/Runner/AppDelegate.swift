import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Mirror Android's allowBackup="false": the encrypted log,
    // photos, documents and export/backup files live in
    // Documents (and plugin data in Application Support), which
    // iOS would otherwise copy into iCloud/device backups. The
    // manual password-encrypted backup file is the restore path.
    BackupExclusion.sweep()
    // Observer rather than a delegate override: no dependence on
    // which lifecycle methods the Flutter base class implements.
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(applicationDidEnterBackgroundNotification),
      name: UIApplication.didEnterBackgroundNotification,
      object: nil
    )
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }

  @objc private func applicationDidEnterBackgroundNotification() {
    let application = UIApplication.shared
    // Files created during the session (exports, backups,
    // photos) get excluded before the system can back them up.
    // A background task keeps the sweep from being cut off by
    // suspension; it is small and best-effort.
    var taskId: UIBackgroundTaskIdentifier = .invalid
    taskId = application.beginBackgroundTask(withName: "zg-backup-exclusion") {
      if taskId != .invalid {
        application.endBackgroundTask(taskId)
        taskId = .invalid
      }
    }
    DispatchQueue.global(qos: .utility).async {
      BackupExclusion.sweep()
      if taskId != .invalid {
        application.endBackgroundTask(taskId)
        taskId = .invalid
      }
    }
  }
}

/// Sets `isExcludedFromBackup` on everything the app stores in
/// Documents and Application Support: the SQLCipher database
/// (plus its schema-version marker and pre-upgrade copies),
/// `photos/`, `documents/`, and any export/backup file written
/// for the share sheet. Caches/tmp are never backed up by iOS,
/// so they need nothing.
///
/// The sweep runs at launch and on entering the background
/// rather than through a Dart channel: every writer (Dart
/// stores, plugins, share exports) is covered without each one
/// having to remember, and no new file can slip into a backup
/// between creation and the next backgrounding — backups run
/// while the app is backgrounded/locked, after this sweep.
enum BackupExclusion {
  static func sweep() {
    let fileManager = FileManager.default
    let roots: [URL] = [
      fileManager.urls(for: .documentDirectory, in: .userDomainMask).first,
      fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first,
    ].compactMap { $0 }
    for root in roots {
      exclude(root)
      guard let enumerator = fileManager.enumerator(
        at: root,
        includingPropertiesForKeys: nil,
        options: [.skipsHiddenFiles]
      ) else { continue }
      for case let url as URL in enumerator {
        exclude(url)
      }
    }
  }

  private static func exclude(_ url: URL) {
    var mutableURL = url
    var values = URLResourceValues()
    values.isExcludedFromBackup = true
    // Best-effort: a single unreadable file must not stop the
    // sweep or crash launch.
    try? mutableURL.setResourceValues(values)
  }
}
