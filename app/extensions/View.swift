
/* ################################################################## */
/* ### Copyright © 2024—2027 Maxim Rysevets. All rights reserved. ### */
/* ################################################################## */

import SwiftUI

public enum Flexibility {
    case none
    case size(CGFloat)
    case infinity
}

extension View {

    @ViewBuilder func flexibility(_ value: Flexibility = .none) -> some View {
        switch value {
            case .size(let size): self.frame(width: size)
            case .infinity      : self.frame(maxWidth: .infinity)
            case .none          : self
        }
    }

    @ViewBuilder func foregroundPolyfill(_ color: Color) -> some View {
        if #available(macOS 14.0, iOS 17.0, *) { self.foregroundStyle(color) }
        else                                   { self.foregroundColor(color) }
    }

    @ViewBuilder func onKeyPressForSelectAll(action: @escaping () -> Void) -> some View {
        if #available(macOS 14.0, *) {
            self.onKeyPress(phases: .down) { press in
                if (press.modifiers == [.command] &&
                    press.characters.contains("a")) { action() }
                return .handled
            }
        } else {
            modifier(SelectAllShortcutModifier(
                action: action
            ))
        }
    }

    @ViewBuilder func pointerStyleLinkPolyfill(_ isEnabled: Bool = true) -> some View {
        if (isEnabled) {
            self.onHover { isInView in
                if (isInView) { NSCursor.pointingHand.push() }
                else          { NSCursor.pop() }
            }
        } else {
            self
        }
    }

    @ViewBuilder func focusEffect<S>(_ shape: S) -> some View where S: Shape {
        if #available(macOS 12.0, *) {
            self.contentShape(.focusEffect, shape)
        } else {
            self
        }
    }

    @ViewBuilder func overlayPolyfill<Content: View>(
        alignment: Alignment = .center,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        ZStack(alignment: alignment) {
            self
            content()
        }
    }

    @ViewBuilder func ignoresSafeArea(isIgnore: Bool = true, _ regions: SafeAreaRegions = .all, edges: Edge.Set = .all) -> some View {
        if (isIgnore)
             { self.ignoresSafeArea(regions, edges: edges) }
        else { self }
    }

    @ViewBuilder func onAppBecomeBackground(_ action: @escaping () -> Void) -> some View {
        self.onReceive(
            NotificationCenter.default.publisher(for: NSApplication.didResignActiveNotification),
            perform: { _ in
                action()
            }
        )
    }

    @ViewBuilder func onAppBecomeForeground(_ action: @escaping () -> Void) -> some View {
        self.onReceive(
            NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification),
            perform: { _ in
                action()
            }
        )
    }

    @ViewBuilder func onWinBecomeForeground(_ action: @escaping (NSWindow) -> Void) -> some View {
        self.onReceive(
            NotificationCenter.default.publisher(for: NSWindow.didBecomeMainNotification),
            perform: { info in
                if let window = info.object as? NSWindow {
                    action(window)
                }
            }
        )
    }

    @ViewBuilder func onWinBecomeBackground(_ action: @escaping (NSWindow) -> Void) -> some View {
        self.onReceive(
            NotificationCenter.default.publisher(for: NSWindow.didResignMainNotification),
            perform: { info in
                if let window = info.object as? NSWindow {
                    action(window)
                }
            }
        )
    }

}

private struct SelectAllShortcutModifier: ViewModifier {
    
    let action: () -> Void
    
    func body(content: Content) -> some View {
        content.overlay (
            Button(action: action) { Text("Select All") }
                .keyboardShortcut("a", modifiers: .command)
                .hidden()
                .accessibilityHidden(true)
                .frame(width: 0, height: 0)
        )
    }
    
}

/* ################################# */
/* ### windowChamelionBackground ### */
/* ################################# */

enum MaterialPolyfill {

    case regular
    case thick
    case thin
    case ultraThin
    case ultraThick

    @available(macOS 12.0, *) public var origin: Material {
        switch self {
            case .regular: .regularMaterial
            case .thick: .thickMaterial
            case .thin: .thinMaterial
            case .ultraThin: .ultraThinMaterial
            case .ultraThick: .ultraThickMaterial
        }
    }

}

extension View {

    @ViewBuilder func windowChamelionBackground(
        windowID          : String? = nil,
        isIgnoreSafeArea  : Bool = true,
        backgroundTint    : Color = .NS[.windowBackgroundColor],
        backgroundTintDark: Color = .NS[.windowBackgroundColor],
        opacity           : Double = 0.7,
        opacityDark       : Double = 0.7,
        material          : MaterialPolyfill = .ultraThin
    ) -> some View {
        self.ignoresSafeArea(isIgnore: isIgnoreSafeArea)
            .background(
                ChamelionBackground(
                    backgroundTint             : backgroundTint    .opacity(opacity),
                    backgroundTintDark         : backgroundTintDark.opacity(opacityDark),
                    backgroundColorFallback    : backgroundTint,
                    backgroundColorDarkFallback: backgroundTintDark,
                    material                   : material
                )
            )
            .onAppear {
                if let windowID = windowID, let window = NSWindow.get(windowID) {
                    window.backgroundColor = .clear
                    window.alphaValue = 1.0
                }
            }
    }

}

struct ChamelionBackground: View {

    @Environment(\.colorScheme) private var colorScheme

    let backgroundTint: Color
    let backgroundTintDark: Color
    let backgroundColorFallback: Color
    let backgroundColorDarkFallback: Color
    let material: MaterialPolyfill

    public var body: some View {
        if #available(macOS 12.0, *) {
            if (self.colorScheme == .dark)
                 { Rectangle().fill(material.origin).overlayPolyfill { self.backgroundTintDark } }
            else { Rectangle().fill(material.origin).overlayPolyfill { self.backgroundTint     } }
        } else {
            if (self.colorScheme == .dark)
                 { self.backgroundColorDarkFallback }
            else { self.backgroundColorFallback     }
        }
    }

}
