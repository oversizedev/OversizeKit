//
// Copyright © 2026 Alexander Romanov
// SettingsViewModelsTests.swift, created on 30.12.2026
//

import FactoryKit
import FactoryTesting
@testable import OversizeKit
import OversizeServices
import Testing

@Suite("Settings view models", .container)
@MainActor
struct SettingsViewModelsTests {
    @Test("Sounds and vibration are loaded and saved")
    func soundsAndVibrations() async {
        let service = register(SettingsServiceMock())
        await service.setSoundsEnabled(true)
        let state = SoundsAndVibrationsSettingsViewState(input: nil)
        let viewModel = SoundsAndVibrationsSettingsViewModel(state: state, input: nil, output: nil)

        await viewModel.handleAction(.onAppear)
        #expect(state.soundsEnabled)
        #expect(state.vibrationEnabled == false)

        await viewModel.handleAction(.onChangeSounds(isEnabled: false))
        await viewModel.handleAction(.onChangeVibration(isEnabled: true))
        #expect(state.soundsEnabled == false)
        #expect(state.vibrationEnabled)
        #expect(await service.soundsEnabled == false)
        #expect(await service.vibrationEnabled)
    }

    @Test("Changing iCloud sync asks to restart the app")
    func cloudKitRestartWarning() async {
        let service = register(SettingsServiceMock())
        let state = SyncSettingsViewState(input: nil)
        let viewModel = SyncSettingsViewModel(state: state, input: nil, output: nil)

        await viewModel.handleAction(.onChangeHealthKit(isEnabled: true))
        #expect(state.isShowRestartWarning == false)

        await viewModel.handleAction(.onChangeCloudKit(isEnabled: true))
        #expect(state.isShowRestartWarning)
        #expect(state.syncStatusTitle == "iCloud is up to date")
        #expect(await service.cloudKitEnabled)
        #expect(await service.healthKitEnabled)
    }

    @Test("The PIN code switch opens the setup when no PIN code is set")
    func pinCodeSwitchWithoutPINCode() async {
        let service = register(SettingsServiceMock())
        let state = SecuritySettingsViewState(input: nil)
        let viewModel = SecuritySettingsViewModel(state: state, input: nil, output: nil)

        await viewModel.handleAction(.onChangePINCode(isEnabled: true))
        #expect(state.destination == .setPINCode)
        #expect(state.pinCodeEnabled == false)
        #expect(await service.pinCodeEnabled == false)
    }

    @Test("The PIN code switch changes the setting when a PIN code is set")
    func pinCodeSwitchWithPINCode() async {
        let service = register(SettingsServiceMock(pinCode: "1234"))
        let state = SecuritySettingsViewState(input: nil)
        let viewModel = SecuritySettingsViewModel(state: state, input: nil, output: nil)

        await viewModel.handleAction(.onChangePINCode(isEnabled: true))
        #expect(state.destination == nil)
        #expect(await service.pinCodeEnabled)

        await viewModel.handleAction(.onChangeStoredPINCode)
        #expect(state.pinCodeEnabled)
        #expect(state.isPINCodeSet)
    }

    @Test("The biometric switch follows the confirmation", arguments: [true, false])
    func biometricSwitch(isConfirmed: Bool) async {
        let service = register(SettingsServiceMock(isBiometricConfirmed: isConfirmed))
        let state = SecuritySettingsViewState(input: nil)
        let viewModel = SecuritySettingsViewModel(state: state, input: nil, output: nil)

        await viewModel.handleAction(.onChangeBiometric(isEnabled: true))
        #expect(state.biometricEnabled == isConfirmed)
        #expect(await service.biometricEnabled == isConfirmed)
    }

    @Test("An app icon without premium opens the store")
    func appIconWithoutPremium() async {
        let state = AppearanceSettingViewState(input: nil)
        let viewModel = AppearanceSettingViewModel(state: state, input: nil, output: nil)

        await viewModel.handleAction(.onTapAppIcon(name: "AppIconDark", isPremium: false))
        #expect(state.destination == .premium)
        #expect(state.selectedIconName == "AppIcon")
    }

    @Test("Advanced appearance rows open their screens")
    func advancedAppearanceDestinations() async {
        let state = AppearanceSettingViewState(input: nil)
        let viewModel = AppearanceSettingViewModel(state: state, input: nil, output: nil)

        await viewModel.handleAction(.onTapFonts)
        #expect(state.destination == .font)
        await viewModel.handleAction(.onTapBorders)
        #expect(state.destination == .border)
        await viewModel.handleAction(.onTapRadius)
        #expect(state.destination == .radius)
    }

    @Test("The font screen switches tabs")
    func fontTabs() async {
        let state = FontSettingViewState(input: nil)
        let viewModel = FontSettingViewModel(state: state, input: nil, output: nil)

        await viewModel.handleAction(.onChangeTab(.other))
        #expect(state.activeTab == .other)
    }

    @Test("Tapping an app selects only that app")
    func aboutAppSelection() async {
        let state = AboutViewState(input: nil)
        let viewModel = AboutViewModel(state: state, input: nil, output: nil)

        await viewModel.handleAction(.onTapApp(id: "2"))
        #expect(state.presentedAppId == "2")
    }

    @Test("Mail from the support and feedback screens opens the composer")
    func mailDestinations() async {
        let mail = SettingsMail(recipient: "support@example.com", subject: "Support", content: "Text")
        let supportState = SupportViewState(input: nil)
        await SupportViewModel(state: supportState, input: nil, output: nil).handleAction(.onTapMail(mail))
        #expect(supportState.destination == .sendMail(to: "support@example.com", subject: "Support", content: "Text"))

        let feedbackState = FeedbackViewState(input: nil)
        await FeedbackViewModel(state: feedbackState, input: nil, output: nil).handleAction(.onTapMail(mail))
        #expect(feedbackState.destination == mail.destination)
    }

    @Test("Mail link escapes the subject and body")
    func mailURL() {
        let mail = SettingsMail(recipient: "support@example.com", subject: "A & B", content: "One\nTwo")
        #expect(mail.url?.absoluteString == "mailto:support@example.com?subject=A%20%26%20B&body=One%0ATwo")
    }
}

@Suite("Set PIN code", .container)
@MainActor
struct SetPINCodeTests {
    @Test("A new PIN code is saved and enabled")
    func setPINCode() async {
        let service = register(SettingsServiceMock())
        let (state, viewModel) = makeModule(.set)
        #expect(state.step == .newPINField)

        state.newPINCode = "1234"
        await viewModel.handleAction(.onEnterNewPINCode)
        #expect(state.step == .confirmNewPINField)

        state.confirmedPINCode = "1234"
        await viewModel.handleAction(.onConfirmNewPINCode)
        #expect(state.isDismissed)
        #expect(await service.getPINCode() == "1234")
        #expect(await service.pinCodeEnabled)
    }

    @Test("A different confirmation starts again")
    func mismatchedConfirmation() async {
        let service = register(SettingsServiceMock())
        let (state, viewModel) = makeModule(.set)
        state.newPINCode = "1234"
        await viewModel.handleAction(.onEnterNewPINCode)
        state.confirmedPINCode = "4321"
        await viewModel.handleAction(.onConfirmNewPINCode)

        #expect(state.step == .newPINField)
        #expect(state.authState == .error)
        #expect(state.newPINCode.isEmpty)
        #expect(state.confirmedPINCode.isEmpty)
        #expect(state.isDismissed == false)
        #expect(await service.isSetPinCode() == false)
    }

    @Test("Updating requires the current PIN code")
    func updatePINCode() async {
        let service = register(SettingsServiceMock(pinCode: "1111"))
        let (state, viewModel) = makeModule(.update)
        #expect(state.step == .oldPINField)

        state.oldPINCode = "2222"
        await viewModel.handleAction(.onEnterOldPINCode)
        #expect(state.step == .oldPINField)
        #expect(state.authState == .error)
        #expect(state.oldPINCode.isEmpty)

        state.oldPINCode = "1111"
        await viewModel.handleAction(.onEnterOldPINCode)
        state.newPINCode = "1234"
        await viewModel.handleAction(.onEnterNewPINCode)
        state.confirmedPINCode = "1234"
        await viewModel.handleAction(.onConfirmNewPINCode)
        #expect(state.isDismissed)
        #expect(await service.getPINCode() == "1234")
    }

    private func makeModule(_ action: PINCodeAction) -> (SetPINCodeViewState, SetPINCodeViewModel) {
        let input = SetPINCodeInput(action: action)
        let state = SetPINCodeViewState(input: input)
        return (state, SetPINCodeViewModel(state: state, input: input, output: nil))
    }
}

@MainActor
private func register(_ service: SettingsServiceMock) -> SettingsServiceMock {
    Container.shared.settingsService.register { service }
    return service
}
