// SPDX-License-Identifier: GPL-3.0-or-later
// Fork-owned: a Praxis-tinted switch for Settings rows that already show their
// own title, where a labelled PraxisSettingsToggle chip would repeat it.

import SwiftUI

/// Drop-in for `.toggleStyle(.switch)`: same footprint and label handling,
/// drawn with the Praxis chip colours (soft tint and border when on, faint
/// grey when off). Honours `.labelsHidden()` and `.controlSize`.
struct PraxisSwitchToggleStyle: ToggleStyle {
    /// Colour when on. Defaults to the same green as `PraxisSettingsToggle`.
    var accent: Color? = nil

    func makeBody(configuration: Configuration) -> some View {
        if #available(macOS 15, *) {
            PraxisSwitchBody(configuration: configuration, accent: accent)
        } else {
            // `labelsHidden()` is only readable from macOS 15; keep the system switch before that.
            Toggle(isOn: configuration.$isOn) { configuration.label }
                .toggleStyle(.switch)
        }
    }
}

extension ToggleStyle where Self == PraxisSwitchToggleStyle {
    static var praxisSwitch: PraxisSwitchToggleStyle { PraxisSwitchToggleStyle() }
}

@available(macOS 15, *)
private struct PraxisSwitchBody: View {
    let configuration: ToggleStyleConfiguration
    let accent: Color?

    @Environment(\.labelsVisibility) private var labelsVisibility
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.controlSize) private var controlSize
    @State private var isHovered = false

    private var isOn: Bool { configuration.isOn }
    private var onTint: Color { accent ?? Color(nsColor: .systemGreen) }

    private var trackSize: CGSize {
        switch controlSize {
        case .mini: CGSize(width: 24, height: 14)
        case .small: CGSize(width: 28, height: 16)
        default: CGSize(width: 34, height: 20)
        }
    }

    var body: some View {
        HStack(spacing: 8) {
            if labelsVisibility != .hidden {
                configuration.label
            }
            track
        }
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }
        }
    }

    private var track: some View {
        let size = trackSize
        let inset: CGFloat = 2
        let knob = size.height - inset * 2

        return Button {
            configuration.isOn.toggle()
        } label: {
            Capsule(style: .continuous)
                .fill(trackFill)
                .overlay {
                    Capsule(style: .continuous).strokeBorder(trackBorder, lineWidth: 1)
                }
                .overlay(alignment: isOn ? .trailing : .leading) {
                    Circle()
                        .fill(knobFill)
                        .frame(width: knob, height: knob)
                        .padding(inset)
                }
                .frame(width: size.width, height: size.height)
                .contentShape(Capsule(style: .continuous))
        }
        .buttonStyle(.plain)
        .praxisNoFocusRing()
        .opacity(isEnabled ? 1 : 0.45)
        .onHover { isHovered = isEnabled && $0 }
        .animation(.snappy(duration: 0.15), value: isOn)
        .animation(.easeOut(duration: 0.15), value: isHovered)
    }

    private var trackFill: Color {
        if isOn { return onTint.opacity(isHovered ? 0.28 : 0.22) }
        return Color.primary.opacity(isHovered ? 0.08 : 0.05)
    }

    private var trackBorder: Color {
        isOn ? onTint.opacity(0.55) : Color.primary.opacity(0.15)
    }

    private var knobFill: Color {
        isOn ? onTint : Color.primary.opacity(0.35)
    }
}
