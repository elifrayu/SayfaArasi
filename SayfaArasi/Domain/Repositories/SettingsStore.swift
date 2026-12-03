//
//  SettingStore.swift
//  SayfaArasi
//
//  Created by elif uyar on 3.12.2026.
//

import Foundation
//anyobjetc-> bu fonksiyona sadece classlar uyabilir
protocol SettingsStore: AnyObject{
    var isDarkMode: Bool {get set}
    var language: String{get set}
}

