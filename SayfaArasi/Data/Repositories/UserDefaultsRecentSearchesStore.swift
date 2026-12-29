//
//  UserDefaultsRecentSearchesStore.swift
//  SayfaArasi
//

import Foundation

final class UserDefaultsRecentSearchesStore: RecentSearchesStore {

    private let defaults: UserDefaults
    private let key = "recent_searches"
    private let maxCount = 5

    private(set) var searches: [String] = []

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        searches = defaults.stringArray(forKey: key) ?? []
    }

    func add(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }

        searches.removeAll { $0.lowercased() == trimmed.lowercased() }
        searches.insert(trimmed, at: 0)
        searches = Array(searches.prefix(maxCount))
        defaults.set(searches, forKey: key)
    }
}
