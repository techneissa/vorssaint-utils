// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import SwiftUI

struct QuickToolsSettings: View {
    @Environment(\.colorScheme) private var colorScheme
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var features = FeatureRuntime.shared
    @ObservedObject private var permissions = Permissions.shared
    @ObservedObject private var micMute = MicMuteService.shared
    @ObservedObject private var quickToggles = QuickTogglesService.shared
    @ObservedObject private var launcher = QuickLauncherService.shared
    @ObservedObject private var cameraPreview = CameraPreviewService.shared
    @ObservedObject private var scratchpad = ScratchpadService.shared
    @ObservedObject private var brightness = BrightnessService.shared
    @AppStorage(DefaultsKey.quickLauncherShortcutEnabled) private var launcherShortcutEnabled = true
    @AppStorage(DefaultsKey.micMuteShortcutEnabled) private var micShortcutEnabled = false
    @AppStorage(DefaultsKey.micMuteFollowCallApps) private var micFollowCallApps = false
    @AppStorage(DefaultsKey.quitAppsShortcutEnabled) private var quitAllShortcutEnabled = false
    @AppStorage(DefaultsKey.quitAppsExceptFrontShortcutEnabled) private var quitOthersShortcutEnabled = false
    @AppStorage(DefaultsKey.cameraPreviewShortcutEnabled) private var cameraShortcutEnabled = false
    @AppStorage(DefaultsKey.scratchpadShortcutEnabled) private var scratchpadShortcutEnabled = false
    @AppStorage(DefaultsKey.scratchpadRetention) private var scratchpadRetention = ScratchpadRetention.never.rawValue
    @AppStorage(DefaultsKey.scratchpadCloseOnClickOutside) private var scratchpadCloseOnClickOutside = true
    @AppStorage(DefaultsKey.scratchpadBackgroundOpacity) private var scratchpadBackgroundOpacity = 0.0
    @AppStorage(DefaultsKey.scratchpadTextSize) private var scratchpadTextSize = ScratchpadSupport.defaultTextSize
    @AppStorage(DefaultsKey.micMuteMenuBarIndicator) private var micMenuBarIndicator = false
    @AppStorage(DefaultsKey.cleaningModeKeepScreenVisible) private var cleaningModeKeepScreenVisible = false

    var body: some View {
        Form {
            if AppFeature.quickLauncher.isAvailable {
                Section {
                    PraxisButton(l10n.s.launcherOpenNow, icon: "square.grid.2x2", role: .secondary) {
                        QuickLauncherService.shared.show()
                    }
                    Text(l10n.s.launcherCaption)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(l10n.s.launcherEditHint)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                    PraxisSettingsToggle(label: l10n.s.quickToolShortcutToggle, isOn: $launcherShortcutEnabled)
                        .onChange(of: launcherShortcutEnabled) { _, _ in
                            QuickLauncherService.shared.syncWithPreferences()
                        }
                    ShortcutPreferenceRow(role: .quickLauncher,
                                          isEnabled: launcherShortcutEnabled) {
                        QuickLauncherService.shared.syncWithPreferences()
                    }
                    if launcherShortcutEnabled, launcher.shortcutRegistrationFailed {
                        Text(l10n.s.shortcutUnavailable)
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                } header: {
                    Text(l10n.s.launcherName)
                }
                .settingsFormSectionAnchor(.quickLauncher)
            }

            if AppFeature.quickToggles.isAvailable {
                Section {
                    PraxisButton(colorScheme == .dark
                                    ? FeatureStrings.quickToggles(l10n.language).darkModeToLight
                                    : FeatureStrings.quickToggles(l10n.language).darkModeToDark,
                                 icon: colorScheme == .dark ? "sun.max.fill" : "moon.fill",
                                 role: .secondary) {
                        QuickTogglesService.shared.toggleDarkMode()
                    }
                    if brightness.keyboardLightEnabled != nil {
                        PraxisSettingsToggle(
                            label: FeatureStrings.brightness(l10n.language).keyboardLight,
                            icon: "keyboard",
                            isOn: Binding(
                                get: { brightness.keyboardLightEnabled ?? false },
                                set: { brightness.setKeyboardLightEnabled($0) }
                            )
                        )
                        HStack(spacing: 8) {
                            Slider(value: Binding(
                                get: { Double(brightness.keyboardLightLevel ?? 0) },
                                set: { brightness.setKeyboardLightLevel(Float($0)) }
                            ), in: 0...1, onEditingChanged: brightness.keyboardLightDragChanged)
                            .accessibilityLabel(
                                FeatureStrings.brightness(l10n.language).keyboardLight)
                            Text("\(Int(((brightness.keyboardLightLevel ?? 0) * 100).rounded()))%")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                                .frame(width: 34, alignment: .trailing)
                        }
                    }
                    DiskExclusionsList()
                    Text(FeatureStrings.quickToggles(l10n.language).panelCaption)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } header: {
                    Text(FeatureStrings.quickToggles(l10n.language).pageTitle)
                }
                .settingsFormSectionAnchor(.quickToggles)
                .onAppear { brightness.refreshKeyboardLight() }
            }

            if AppFeature.quitApps.isAvailable {
                Section {
                    PraxisButton(FeatureStrings.quickToggles(l10n.language).quitAllTitle,
                                 icon: "xmark.app",
                                 role: .secondary) {
                        QuickTogglesService.shared.showQuitApps()
                    }
                    QuitAllExceptionsList()
                    PraxisSettingsToggle(label: "\(l10n.s.quickToolShortcutToggle): \(FeatureStrings.quickToggles(l10n.language).quitAllTitle)",
                                         isOn: $quitAllShortcutEnabled)
                        .onChange(of: quitAllShortcutEnabled) { _, _ in
                            QuickTogglesService.shared.syncWithPreferences()
                        }
                    ShortcutPreferenceRow(role: .quitAll,
                                          isEnabled: quitAllShortcutEnabled) {
                        QuickTogglesService.shared.syncWithPreferences()
                    }
                    if quitAllShortcutEnabled, quickToggles.shortcutRegistrationFailed {
                        Text(l10n.s.shortcutUnavailable)
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                    PraxisSettingsToggle(label: "\(l10n.s.quickToolShortcutToggle): \(FeatureStrings.quickToggles(l10n.language).quitOthersTitle)",
                                         isOn: $quitOthersShortcutEnabled)
                        .onChange(of: quitOthersShortcutEnabled) { _, _ in
                            QuickTogglesService.shared.syncWithPreferences()
                        }
                    ShortcutPreferenceRow(role: .quitAllExceptFront,
                                          isEnabled: quitOthersShortcutEnabled) {
                        QuickTogglesService.shared.syncWithPreferences()
                    }
                    if quitOthersShortcutEnabled, quickToggles.othersShortcutRegistrationFailed {
                        Text(l10n.s.shortcutUnavailable)
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                    Text(l10n.s.quitAppsCaption)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } header: {
                    Text(l10n.s.quitAppsName)
                }
                .settingsFormSectionAnchor(.quitApps)
            }

            if AppFeature.micMute.isAvailable {
                Section {
                    PraxisButton(micMute.isMuted ? l10n.s.micUnmuteName : l10n.s.micMuteName,
                                 icon: micMute.controlSymbol,
                                 role: .secondary) {
                        MicMuteService.shared.toggle()
                    }
                    microphoneStatus
                    Text(l10n.s.micMuteCaption)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    PraxisSettingsToggle(label: l10n.s.micMuteFollowCallAppsToggle, isOn: $micFollowCallApps)
                        .onChange(of: micFollowCallApps) { _, _ in
                            micMute.syncWithPreferences()
                        }
                    Text(l10n.s.micMuteFollowCallAppsCaption)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    PraxisSettingsToggle(label: l10n.s.micMuteMenuBarToggle, isOn: $micMenuBarIndicator)
                    Text(l10n.s.micMuteMenuBarCaption)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    PraxisSettingsToggle(label: l10n.s.quickToolShortcutToggle, isOn: $micShortcutEnabled)
                        .onChange(of: micShortcutEnabled) { _, _ in
                            MicMuteService.shared.syncWithPreferences()
                        }
                    ShortcutPreferenceRow(role: .micMute,
                                          isEnabled: micShortcutEnabled) {
                        MicMuteService.shared.syncWithPreferences()
                    }
                    if micShortcutEnabled, micMute.shortcutRegistrationFailed {
                        Text(l10n.s.shortcutUnavailable)
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                } header: {
                    Text(l10n.s.micMuteName)
                }
                .settingsFormSectionAnchor(.micMute)
            } else if micMute.warning != nil {
                Section(l10n.s.micMuteName) { microphoneStatus }
                    .settingsFormSectionAnchor(.micMute)
            }

            if AppFeature.cameraPreview.isAvailable {
                Section {
                    PraxisButton(FeatureStrings.cameraPreview(l10n.language).openButton,
                                 icon: "web.camera", role: .secondary) {
                        CameraPreviewService.shared.show()
                    }
                    Text(FeatureStrings.cameraPreview(l10n.language).panelCaption)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    PraxisSettingsToggle(label: l10n.s.quickToolShortcutToggle, isOn: $cameraShortcutEnabled)
                        .onChange(of: cameraShortcutEnabled) { _, _ in
                            CameraPreviewService.shared.syncWithPreferences()
                        }
                    ShortcutPreferenceRow(role: .cameraPreview,
                                          isEnabled: cameraShortcutEnabled) {
                        CameraPreviewService.shared.syncWithPreferences()
                    }
                    if cameraShortcutEnabled, cameraPreview.shortcutRegistrationFailed {
                        Text(l10n.s.shortcutUnavailable)
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                    if permissions.camera == .denied {
                        CameraPermissionRow()
                    }
                } header: {
                    Text(FeatureStrings.cameraPreview(l10n.language).pageTitle)
                }
                .settingsFormSectionAnchor(.cameraPreview)
            }

            if AppFeature.wallpaper.isAvailable {
                Section {
                    PraxisSettingsToggle(label: FeatureStrings.wallpaper(l10n.language).applyAllDisplays,
                                         isOn: Binding(
                                          get: { WallpaperService.shared.applyAllDisplays },
                                          set: { WallpaperService.shared.applyAllDisplays = $0 }
                                         ))
                    PraxisButton(FeatureStrings.wallpaper(l10n.language).openSystemSettings,
                                 icon: "gearshape",
                                 role: .secondary) {
                        WallpaperService.shared.openSystemWallpaperSettings()
                    }
                } header: {
                    Text(FeatureStrings.wallpaper(l10n.language).pageTitle)
                }
                .settingsFormSectionAnchor(.wallpaper)
            }

            if AppFeature.scratchpad.isAvailable {
                Section {
                    PraxisButton(FeatureStrings.scratchpad(l10n.language).openButton,
                                 icon: "note.text", role: .secondary) {
                        ScratchpadService.shared.show()
                    }
                    Text(FeatureStrings.scratchpad(l10n.language).panelCaption)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Picker(FeatureStrings.scratchpad(l10n.language).retentionTitle,
                           selection: $scratchpadRetention) {
                        Text(FeatureStrings.scratchpad(l10n.language).retentionNever)
                            .tag(ScratchpadRetention.never.rawValue)
                        Text(FeatureStrings.scratchpad(l10n.language).retentionDay)
                            .tag(ScratchpadRetention.day.rawValue)
                        Text(FeatureStrings.scratchpad(l10n.language).retentionWeek)
                            .tag(ScratchpadRetention.week.rawValue)
                        Text(FeatureStrings.scratchpad(l10n.language).retentionMonth)
                            .tag(ScratchpadRetention.month.rawValue)
                    }
                    Text(FeatureStrings.scratchpad(l10n.language).retentionCaption)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    PraxisSettingsToggle(label: FeatureStrings.scratchpad(l10n.language).closeOnClickOutside, isOn: $scratchpadCloseOnClickOutside)
                        .onChange(of: scratchpadCloseOnClickOutside) { _, _ in
                            ScratchpadService.shared.outsideClickPreferenceDidChange()
                        }
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(FeatureStrings.scratchpad(l10n.language).textSize)
                            Spacer()
                            Text("\(Int(ScratchpadSupport.sanitizedTextSize(scratchpadTextSize)))")
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                        }
                        Slider(value: scratchpadTextSizeBinding,
                               in: ScratchpadSupport.textSizeRange,
                               step: 1)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text(FeatureStrings.scratchpad(l10n.language).backgroundOpacity)
                        Slider(value: scratchpadBackgroundOpacityBinding,
                               in: ScratchpadSupport.backgroundOpacityRange,
                               step: 0.05)
                        HStack {
                            Text(FeatureStrings.scratchpad(l10n.language).backgroundTranslucent)
                            Spacer()
                            Text(FeatureStrings.scratchpad(l10n.language).backgroundOpaque)
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                    PraxisSettingsToggle(label: l10n.s.quickToolShortcutToggle, isOn: $scratchpadShortcutEnabled)
                        .onChange(of: scratchpadShortcutEnabled) { _, _ in
                            ScratchpadService.shared.syncWithPreferences()
                        }
                    ShortcutPreferenceRow(role: .scratchpad,
                                          isEnabled: scratchpadShortcutEnabled) {
                        ScratchpadService.shared.syncWithPreferences()
                    }
                    if scratchpadShortcutEnabled, scratchpad.shortcutRegistrationFailed {
                        Text(l10n.s.shortcutUnavailable)
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                } header: {
                    Text(FeatureStrings.scratchpad(l10n.language).pageTitle)
                }
                .settingsFormSectionAnchor(.scratchpad)
            }

            if AppFeature.cleaningMode.isAvailable {
                Section {
                    PraxisButton(l10n.s.cleaningStartNow, icon: "bubbles.and.sparkles", role: .secondary) {
                        CleaningModeManager.shared.activate()
                    }
                    Text(l10n.s.cleaningPanelCaption)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    PraxisSettingsToggle(
                        label: l10n.s.cleaningKeepScreenVisibleToggle,
                        note: l10n.s.cleaningKeepScreenVisibleCaption,
                        isOn: $cleaningModeKeepScreenVisible
                    )
                } header: {
                    Text(l10n.s.cleaningMenuItem)
                }
                .settingsFormSectionAnchor(.cleaningMode)
            }
        }
        .formStyle(.grouped)
    }

    @ViewBuilder private var microphoneStatus: some View {
        if micMute.isMuted || micMute.warning != nil {
            Label(micMute.warning?.message ?? l10n.s.micMutedHUD,
                  systemImage: micMute.controlSymbol)
                .font(.caption)
                .foregroundStyle(.orange)
        }
        if micMute.warning == .manualRestore {
            PraxisButton(l10n.s.micManualRestoreChecked, role: .secondary, size: .mini) { micMute.acknowledgeManualRestore() }
        }
    }

    private var scratchpadBackgroundOpacityBinding: Binding<Double> {
        Binding(
            get: { ScratchpadSupport.sanitizedBackgroundOpacity(scratchpadBackgroundOpacity) },
            set: { scratchpadBackgroundOpacity = ScratchpadSupport.sanitizedBackgroundOpacity($0) }
        )
    }

    private var scratchpadTextSizeBinding: Binding<Double> {
        Binding(
            get: { ScratchpadSupport.sanitizedTextSize(scratchpadTextSize) },
            set: { scratchpadTextSize = ScratchpadSupport.sanitizedTextSize($0) }
        )
    }
}

/// The camera state has no re-prompt once denied, so the row goes straight
/// to System Settings instead of offering a dead request button.
private struct CameraPermissionRow: View {
    @ObservedObject private var l10n = L10n.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.circle.fill")
                    .foregroundStyle(.orange)
                Text(FeatureStrings.cameraPreview(l10n.language).permName)
                Spacer()
                Text(l10n.s.permissionMissing)
                    .font(.caption)
                    .foregroundStyle(.orange)
            }
            Button(l10n.s.permissionOpenSettings) {
                Permissions.shared.openCameraSettings()
            }
            .controlSize(.small)
        }
    }
}
