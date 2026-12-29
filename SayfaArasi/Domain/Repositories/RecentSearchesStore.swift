//
//  RecentSearchesStore.swift
//  SayfaArasi
//

import Foundation

protocol RecentSearchesStore {
    var searches: [String] { get }
    func add(_ text: String)
}
