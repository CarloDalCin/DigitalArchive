import Flutter
import SwiftUI
import UIKit

/// Immutable item model rendered by `NativeTabBarSwiftUIView`.
struct NativeTabBarItemModel: Identifiable, Equatable {
  let id: Int
  let label: String
  let sfSymbol: String
  let selectedSfSymbol: String?
}

/// Observable state bridge pushed from Flutter into the SwiftUI tab bar.
final class NativeTabBarState: ObservableObject {
  @Published var tabs: [NativeTabBarItemModel]
  @Published var selectedIndex: Int
  @Published var isDark: Bool

  init(tabs: [NativeTabBarItemModel], selectedIndex: Int, isDark: Bool) {
    self.tabs = tabs
    self.selectedIndex = selectedIndex
    self.isDark = isDark
  }
}

/// Applies native iOS 26+ Liquid Glass (`glassEffect`) when compiled with
/// Swift 6.2+ / iOS 26 SDK and running on iOS 26+, falling back cleanly to
/// `.ultraThinMaterial` on earlier SDKs and OS versions.
private struct AdaptiveGlassCapsuleModifier: ViewModifier {
  let isDark: Bool

  func body(content: Content) -> some View {
    #if compiler(>=6.2)
    if #available(iOS 26.0, *) {
      content.glassEffect(.regular.interactive(), in: Capsule())
    } else {
      fallback(content)
    }
    #else
    fallback(content)
    #endif
  }

  @ViewBuilder
  private func fallback(_ content: Content) -> some View {
    content
      .background(Capsule().fill(.ultraThinMaterial))
      .overlay(
        Capsule()
          .strokeBorder(
            Color.white.opacity(isDark ? 0.16 : 0.30),
            lineWidth: 0.8
          )
      )
      .shadow(
        color: Color.black.opacity(isDark ? 0.32 : 0.10),
        radius: 14,
        x: 0,
        y: 6
      )
  }
}

/// SwiftUI floating pill tab bar hosted inside Flutter's `UiKitView`.
struct NativeTabBarSwiftUIView: View {
  @ObservedObject var state: NativeTabBarState
  let onSelect: (Int) -> Void

  @Namespace private var selectionNamespace

  var body: some View {
    HStack(spacing: 4) {
      ForEach(state.tabs) { tab in
        let isSelected = tab.id == state.selectedIndex
        Button {
          withAnimation(.spring(response: 0.34, dampingFraction: 0.78)) {
            state.selectedIndex = tab.id
          }
          onSelect(tab.id)
        } label: {
          VStack(spacing: 2) {
            Image(systemName: isSelected ? (tab.selectedSfSymbol ?? tab.sfSymbol) : tab.sfSymbol)
              .font(.system(size: 19, weight: isSelected ? .semibold : .regular))
            Text(tab.label)
              .font(.system(size: 11, weight: isSelected ? .semibold : .medium))
              .lineLimit(1)
              .minimumScaleFactor(0.8)
          }
          .foregroundColor(isSelected ? .accentColor : .secondary)
          .frame(maxWidth: .infinity, maxHeight: .infinity)
          .background {
            if isSelected {
              Capsule()
                .fill(Color.accentColor.opacity(state.isDark ? 0.24 : 0.14))
                .matchedGeometryEffect(id: "activeTabPill", in: selectionNamespace)
            }
          }
          .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
      }
    }
    .padding(6)
    .frame(height: 58)
    .modifier(AdaptiveGlassCapsuleModifier(isDark: state.isDark))
    .padding(.horizontal, 16)
    .padding(.bottom, 10)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    .preferredColorScheme(state.isDark ? .dark : .light)
    .environment(\.colorScheme, state.isDark ? .dark : .light)
  }
}

/// Weak wrapper so `NativeTabBarFactory` never retains disposed platform views.
private final class WeakTabBarRef {
  weak var view: NativeTabBarPlatformView?

  init(_ view: NativeTabBarPlatformView) {
    self.view = view
  }
}

/// `FlutterPlatformView` wrapping `NativeTabBarSwiftUIView` inside a transparent
/// `UIHostingController`, unregistering itself explicitly on `deinit`.
final class NativeTabBarPlatformView: NSObject, FlutterPlatformView {
  private let viewId: Int64
  private let state: NativeTabBarState
  private let hostingController: UIHostingController<NativeTabBarSwiftUIView>
  private weak var channel: FlutterMethodChannel?
  private let onDeinit: (Int64) -> Void

  init(
    frame: CGRect,
    viewId: Int64,
    args: Any?,
    channel: FlutterMethodChannel,
    onDeinit: @escaping (Int64) -> Void
  ) {
    self.viewId = viewId
    self.channel = channel
    self.onDeinit = onDeinit

    let parsed = Self.parseArguments(args)
    let initialState = NativeTabBarState(
      tabs: parsed.tabs,
      selectedIndex: parsed.selectedIndex,
      isDark: parsed.isDark
    )
    self.state = initialState

    weak var weakChannel = channel
    let capturedViewId = viewId
    let rootView = NativeTabBarSwiftUIView(state: initialState) { selectedIndex in
      weakChannel?.invokeMethod(
        "onTabSelected",
        arguments: [
          "viewId": capturedViewId,
          "index": selectedIndex,
        ]
      )
    }

    let controller = UIHostingController(rootView: rootView)
    controller.view.backgroundColor = .clear
    controller.view.isOpaque = false
    controller.view.frame = frame
    controller.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    self.hostingController = controller

    super.init()
  }

  deinit {
    onDeinit(viewId)
  }

  func view() -> UIView {
    return hostingController.view
  }

  func applyUpdate(args: [String: Any]) {
    let parsed = Self.parseArguments(args)
    DispatchQueue.main.async { [weak self] in
      guard let self = self else { return }
      self.state.isDark = parsed.isDark
      if !parsed.tabs.isEmpty {
        self.state.tabs = parsed.tabs
      }
      self.state.selectedIndex = parsed.selectedIndex
    }
  }

  static func parseArguments(
    _ rawArgs: Any?
  ) -> (tabs: [NativeTabBarItemModel], selectedIndex: Int, isDark: Bool) {
    guard let dict = rawArgs as? [String: Any] else {
      return (tabs: [], selectedIndex: 0, isDark: false)
    }

    let selectedIndex = dict["selectedIndex"] as? Int ?? 0
    let brightness = dict["brightness"] as? String ?? "light"
    let rawTabs = dict["tabs"] as? [[String: Any]] ?? []

    var tabs: [NativeTabBarItemModel] = []
    for (index, item) in rawTabs.enumerated() {
      let label = item["label"] as? String ?? ""
      let sfSymbol = item["sfSymbol"] as? String ?? "circle"
      let selectedSfSymbol = item["selectedSfSymbol"] as? String
      tabs.append(
        NativeTabBarItemModel(
          id: index,
          label: label,
          sfSymbol: sfSymbol,
          selectedSfSymbol: selectedSfSymbol
        )
      )
    }

    return (tabs: tabs, selectedIndex: selectedIndex, isDark: brightness == "dark")
  }
}

/// Factory registering `digital_archive/native_tab_bar` Platform Views and
/// tracking live instances via weak references only.
final class NativeTabBarFactory: NSObject, FlutterPlatformViewFactory {
  static let viewType = "digital_archive/native_tab_bar"

  private weak var channel: FlutterMethodChannel?
  private var views: [Int64: WeakTabBarRef] = [:]

  init(channel: FlutterMethodChannel) {
    self.channel = channel
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    pruneDeadReferences()

    guard let activeChannel = channel else {
      return PlaceholderPlatformView(frame: frame)
    }

    let platformView = NativeTabBarPlatformView(
      frame: frame,
      viewId: viewId,
      args: args,
      channel: activeChannel
    ) { [weak self] disposedViewId in
      self?.unregister(viewId: disposedViewId)
    }

    views[viewId] = WeakTabBarRef(platformView)
    return platformView
  }

  func updateView(arguments args: Any?) -> Bool {
    pruneDeadReferences()

    guard
      let dict = args as? [String: Any],
      let rawViewId = dict["viewId"] as? NSNumber
    else {
      return false
    }

    let viewId = rawViewId.int64Value
    guard let targetView = views[viewId]?.view else {
      views.removeValue(forKey: viewId)
      return false
    }

    targetView.applyUpdate(args: dict)
    return true
  }

  private func unregister(viewId: Int64) {
    views.removeValue(forKey: viewId)
    pruneDeadReferences()
  }

  private func pruneDeadReferences() {
    views = views.filter { $0.value.view != nil }
  }
}

/// Minimal fallback view used only if the MethodChannel was released unexpectedly.
private final class PlaceholderPlatformView: NSObject, FlutterPlatformView {
  private let emptyView: UIView

  init(frame: CGRect) {
    self.emptyView = UIView(frame: frame)
    self.emptyView.backgroundColor = .clear
    super.init()
  }

  func view() -> UIView {
    return emptyView
  }
}
