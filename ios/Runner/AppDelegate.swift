import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  private let channelName = "com.werewolf.office_archiving/open_file"
  private var methodChannel: FlutterMethodChannel?
  private var pendingPath: String?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    // الإقلاع البارد عبر فتح ملف.
    if let url = launchOptions?[.url] as? URL, url.isFileURL {
      pendingPath = stageFile(url)
    }

    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(name: channelName, binaryMessenger: controller.binaryMessenger)
      channel.setMethodCallHandler { [weak self] call, result in
        if call.method == "getInitialFile" {
          result(self?.pendingPath)
          self?.pendingPath = nil
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
      methodChannel = channel
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  override func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
    if url.isFileURL {
      guard let staged = stageFile(url) else { return false }
      pendingPath = staged
      // التطبيق يعمل بالفعل → ادفع الملف فوراً إلى Flutter.
      methodChannel?.invokeMethod("openFile", arguments: staged)
      return true
    }
    return false
  }

  /// ينسخ الملف الوارد إلى مجلد مؤقت داخل الـ sandbox ليكون قابلاً للقراءة من Dart،
  /// مع التعامل مع الموارد المحمية أمنياً (LSSupportsOpeningDocumentsInPlace).
  private func stageFile(_ url: URL) -> String? {
    let needsAccess = url.startAccessingSecurityScopedResource()
    defer { if needsAccess { url.stopAccessingSecurityScopedResource() } }

    let fm = FileManager.default
    let dir = fm.temporaryDirectory.appendingPathComponent("received", isDirectory: true)
    try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
    let dest = dir.appendingPathComponent(url.lastPathComponent)
    try? fm.removeItem(at: dest)
    do {
      try fm.copyItem(at: url, to: dest)
      return dest.path
    } catch {
      return nil
    }
  }
}
