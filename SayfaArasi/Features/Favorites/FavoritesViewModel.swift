//
//  FavoritesViewModel.swift
//  SayfaArasi
//
//  Created by elif uyar on 24.11.2026.
//

import Foundation

final class FavoritesViewModel {
    
    var onChange: (() -> Void)?
    private(set) var books: [Book] = []
    
    private let favoritesStore: FavoritesStore
    
    init(favoritesStore: FavoritesStore) {
        self.favoritesStore = favoritesStore
    }
    var isEmpty: Bool {
            books.isEmpty
        }

        func load() {
            books = favoritesStore.favorites
            onChange?()
        }

        func remove(at index: Int) {
            let book = books[index]
            favoritesStore.remove(id: book.id)
            books.remove(at: index)
        }

}
