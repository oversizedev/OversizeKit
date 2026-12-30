//
// Copyright © 2026 Alexander Romanov
// SettingsIcon.swift, created on 30.12.2026
//

import OversizeResources
import OversizeUI
import SwiftUI

enum SettingsIcon {
    case appearance
    case sync
    case security
    case sounds
    case vibration
    case notifications
    case help
    case chat
    case updates
    case info
    case debug
    case debugInfo
    case font
    case border
    case radius
    case appStore
    case mail
    case telegram
    case rate
    case idea
    case share

    func image(_ style: IconStyle) -> Image {
        switch style {
        case .line: line
        case .fill: fill
        case .twoTone: twoTone
        }
    }

    private var line: Image {
        switch self {
        case .appearance: Image.Design.paintingPalette
        case .sync: Image.Weather.cloud2
        case .security: Image.Base.lock
        case .sounds: Image.Base.volumeUp
        case .vibration: Image.Mobile.vibration
        case .notifications: Image.Base.notification
        case .help: Image.Alert.Help.circle
        case .chat: Image.Base.chat
        case .updates: Image.Base.star
        case .info: Image.Base.Info.circle
        case .debug: Image.Base.game
        case .debugInfo: Image.Base.document
        case .font: Image.Editor.Font.square
        case .border: Image.Design.VerticalMirror.square
        case .radius: Image.Design.path
        case .appStore: Image.Brands.appStore
        case .mail: Image.Email.email
        case .telegram: Image.Brands.telegram
        case .rate: Image.Base.heart
        case .idea: Image.Electricity.lamp
        case .share: Image.Base.send
        }
    }

    private var fill: Image {
        switch self {
        case .appearance: Image.Design.PaintingPalette.fill
        case .sync: Image.Weather.Cloud.Square.fill
        case .security: Image.Base.Lock.fill
        case .sounds: Image.Base.VolumeUp.fill
        case .vibration: Image.Mobile.Vibration.fill
        case .notifications: Image.Base.Notification.fill
        case .help: Image.Alert.Help.Circle.fill
        case .chat: Image.Base.Chat.fill
        case .updates: Image.Base.Star.fill
        case .info: Image.Base.Info.Circle.fill
        case .debug: Image.Base.Game.fill
        case .debugInfo: Image.Base.Document.fill
        case .font: Image.Editor.Font.Square.fill
        case .border: Image.Design.VerticalMirror.Square.fill
        case .radius: Image.Design.Path.fill
        case .appStore: Image.Brands.AppStore.fill
        case .mail: Image.Email.Email.fill
        case .telegram: Image.Brands.Telegram.fill
        case .rate: Image.Base.Heart.fill
        case .idea: Image.Electricity.Lamp.fill
        case .share: Image.Base.Send.fill
        }
    }

    private var twoTone: Image {
        switch self {
        case .appearance: Image.Design.PaintingPalette.twoTone
        case .sync: Image.Weather.Cloud.Square.twoTone
        case .security: Image.Base.Lock.TwoTone.fill
        case .sounds: Image.Base.VolumeUp.TwoTone.fill
        case .vibration: Image.Mobile.Vibration.twoTone
        case .notifications: Image.Base.Notification.TwoTone.fill
        case .help: Image.Alert.Help.Circle.twoTone
        case .chat: Image.Base.Chat.twoTone
        case .updates: Image.Base.Star.TwoTone.fill
        case .info: Image.Base.Info.Circle.twoTone
        case .debug: Image.Base.Game.twoTone
        case .debugInfo: Image.Base.Document.twoTone
        case .font: Image.Editor.Font.Square.TwoTone.fill
        case .border: Image.Design.VerticalMirror.Square.TwoTone.fill
        case .radius: Image.Design.Path.twoTone
        case .appStore: Image.Brands.AppStore.twoTone
        case .mail: Image.Email.Email.twoTone
        case .telegram: Image.Brands.Telegram.twoTone
        case .rate: Image.Base.Heart.TwoTone.fill
        case .idea: Image.Electricity.Lamp.TwoTone.fill
        case .share: Image.Base.Send.TwoTone.fill
        }
    }
}
