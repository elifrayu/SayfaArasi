//
//  UserDefaultsSettingsStore.swift
//  SayfaArasi
//
//  Created by elif uyar on 3.12.2026.
//

import Foundation

final class UserDefaultsSettingsStore: SettingsStore {

    private let defaults: UserDefaults
    private let darkModeKey = "is_dark_mode"
    private let languageKey = "app_language"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var isDarkMode: Bool {
        get { defaults.bool(forKey: darkModeKey) }
        set { defaults.set(newValue, forKey: darkModeKey) }
    }
    var language: String{
        get { defaults.string(forKey: languageKey) ?? "tr" }
        set { defaults.set(newValue, forKey: languageKey) }
    }
    
}
