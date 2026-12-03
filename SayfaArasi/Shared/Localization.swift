//
//  Localization.swift
//  SayfaArasi
//
//  Created by elif uyar on 3.12.2026.
//

import Foundation

// Uygulama içinden seçilen dile göre çeviri getirir.
// iOS normalde telefonun dilini kullanır; biz seçilen dilin
// klasöründen (en.lproj / tr.lproj) okuyarak bunu değiştiriyoruz.
enum Localization {

    
    private static var currentLanguageBundle: Bundle = .main

    static func changeLanguage(to languageCode: String) {
        guard let path = Bundle.main.path(forResource: languageCode, ofType: "lproj"),
              let languageBundle = Bundle(path: path) else {
            currentLanguageBundle = .main
            return
        }
        currentLanguageBundle = languageBundle
    }

    static func text(_ key: String) -> String {
        NSLocalizedString(key, bundle: currentLanguageBundle, comment: "")
    }
}
