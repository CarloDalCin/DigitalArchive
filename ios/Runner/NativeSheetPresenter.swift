import Flutter
import SwiftUI
import UIKit

/// Action item rendered by `NativeActionSheetView`.
private struct NativeSheetActionModel: Identifiable {
  let id: String
  let title: String
  let subtitle: String?
  let sfSymbol: String?
  let isSelected: Bool
  let isDestructive: Bool
}

/// SwiftUI modal sheet body presented inside a UIKit `UISheetPresentationController`.
private struct NativeActionSheetView: View {
  let title: String?
  let message: String?
  let cancelLabel: String
  let isDark: Bool
  let actions: [NativeSheetActionModel]
  let onSelect: (String) -> Void
  let onCancel: () -> Void

  var body: some View {
    NavigationView {
      List {
        if let message = message, !message.isEmpty {
          Section {
            Text(message)
              .font(.subheadline)
              .foregroundColor(.secondary)
          }
        }
        Section {
          ForEach(actions) { action in
            Button {
              onSelect(action.id)
            } label: {
              HStack(spacing: 12) {
                if let sfSymbol = action.sfSymbol, !sfSymbol.isEmpty {
                  Image(systemName: sfSymbol)
                    .foregroundColor(action.isDestructive ? .red : .accentColor)
                    .frame(width: 24)
                }
                VStack(alignment: .leading, spacing: 2) {
                  Text(action.title)
                    .font(.body.weight(action.isSelected ? .semibold : .regular))
                    .foregroundColor(action.isDestructive ? .red : .primary)
                  if let subtitle = action.subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                      .font(.caption)
                      .foregroundColor(.secondary)
                  }
                }
                Spacer()
                if action.isSelected {
                  Image(systemName: "checkmark")
                    .font(.body.weight(.semibold))
                    .foregroundColor(.accentColor)
                }
              }
              .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
          }
        }
      }
      .listStyle(.insetGrouped)
      .navigationTitle(title ?? "")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button(cancelLabel, action: onCancel)
        }
      }
    }
    .navigationViewStyle(.stack)
    .preferredColorScheme(isDark ? .dark : .light)
  }
}

/// Ensures `FlutterResult` is invoked exactly once across tap, cancel, and swipe dismiss.
private final class SheetResultGuard {
  private var completed = false
  private let completion: (String?) -> Void

  init(completion: @escaping (String?) -> Void) {
    self.completion = completion
  }

  func resolve(_ value: String?) {
    guard !completed else { return }
    completed = true
    completion(value)
  }
}

/// Weakly retained delegate handling interactive swipe-to-dismiss on `UISheetPresentationController`.
private final class SheetDismissDelegate: NSObject, UIAdaptivePresentationControllerDelegate {
  private let onDismiss: () -> Void

  init(onDismiss: @escaping () -> Void) {
    self.onDismiss = onDismiss
    super.init()
  }

  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
    onDismiss()
  }
}

/// Handles `MethodChannel('digital_archive/native_ios')` calls (`isSupported`,
/// `updateTabBar`, and `showSheet`) for the optional iOS SwiftUI bridge.
final class NativeSheetPresenter: NSObject {
  static let channelName = "digital_archive/native_ios"

  private let channel: FlutterMethodChannel
  private let tabBarFactory: NativeTabBarFactory
  private var activeDismissDelegate: SheetDismissDelegate?

  init(channel: FlutterMethodChannel, tabBarFactory: NativeTabBarFactory) {
    self.channel = channel
    self.tabBarFactory = tabBarFactory
    super.init()

    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call: call, result: result)
    }
  }

  private func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "isSupported":
      var liquidGlassNative = false
      #if compiler(>=6.2)
      if #available(iOS 26.0, *) {
        liquidGlassNative = true
      }
      #endif
      result([
        "supported": true,
        "iosVersion": UIDevice.current.systemVersion,
        "liquidGlassNative": liquidGlassNative,
      ])

    case "updateTabBar":
      result(tabBarFactory.updateView(arguments: call.arguments))

    case "showSheet":
      guard let args = call.arguments as? [String: Any] else {
        result(nil)
        return
      }
      presentSheet(args: args, result: result)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func presentSheet(args: [String: Any], result: @escaping FlutterResult) {
    DispatchQueue.main.async { [weak self] in
      guard let self = self else {
        result(nil)
        return
      }
      guard let presenter = Self.topViewController() else {
        result(nil)
        return
      }

      let title = args["title"] as? String
      let message = args["message"] as? String
      let cancelLabel = (args["cancelLabel"] as? String) ?? NSLocalizedString("Cancel", comment: "")
      let brightness = args["brightness"] as? String ?? "light"
      let isDark = brightness == "dark"
      let detentNames = args["detents"] as? [String] ?? ["medium", "large"]
      let rawActions = args["actions"] as? [[String: Any]] ?? []

      let actions: [NativeSheetActionModel] = rawActions.compactMap { dict in
        guard let id = dict["id"] as? String, let actionTitle = dict["title"] as? String else {
          return nil
        }
        return NativeSheetActionModel(
          id: id,
          title: actionTitle,
          subtitle: dict["subtitle"] as? String,
          sfSymbol: dict["sfSymbol"] as? String,
          isSelected: dict["isSelected"] as? Bool ?? false,
          isDestructive: dict["isDestructive"] as? Bool ?? false
        )
      }

      let resultGuard = SheetResultGuard { [weak self] selectedId in
        self?.activeDismissDelegate = nil
        result(selectedId)
      }

      weak var weakHosting: UIViewController?
      let sheetView = NativeActionSheetView(
        title: title,
        message: message,
        cancelLabel: cancelLabel,
        isDark: isDark,
        actions: actions,
        onSelect: { selectedId in
          weakHosting?.dismiss(animated: true) {
            resultGuard.resolve(selectedId)
          }
        },
        onCancel: {
          weakHosting?.dismiss(animated: true) {
            resultGuard.resolve(nil)
          }
        }
      )

      let hosting = UIHostingController(rootView: sheetView)
      hosting.overrideUserInterfaceStyle = isDark ? .dark : .light
      hosting.modalPresentationStyle = .pageSheet
      weakHosting = hosting

      let dismissDelegate = SheetDismissDelegate {
        resultGuard.resolve(nil)
      }
      self.activeDismissDelegate = dismissDelegate
      hosting.presentationController?.delegate = dismissDelegate

      if let sheet = hosting.sheetPresentationController {
        var resolvedDetents: [UISheetPresentationController.Detent] = []
        for name in detentNames {
          switch name {
          case "medium":
            resolvedDetents.append(.medium())
          case "large":
            resolvedDetents.append(.large())
          default:
            break
          }
        }
        sheet.detents = resolvedDetents.isEmpty ? [.medium(), .large()] : resolvedDetents
        sheet.prefersGrabberVisible = true
        sheet.preferredCornerRadius = 28
      }

      presenter.present(hosting, animated: true)
    }
  }

  /// UIScene-safe lookup for the active topmost view controller.
  private static func topViewController() -> UIViewController? {
    let windowScenes = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
    let activeScene = windowScenes.first { $0.activationState == .foregroundActive }
      ?? windowScenes.first
    guard let root = activeScene?.windows.first(where: { $0.isKeyWindow })?.rootViewController
      ?? activeScene?.windows.first?.rootViewController
    else {
      return nil
    }

    var current = root
    while let presented = current.presentedViewController {
      current = presented
    }
    return current
  }
}
