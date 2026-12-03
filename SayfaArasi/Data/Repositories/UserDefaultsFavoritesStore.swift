//
//  Untitled.swift
//  SayfaArasi
//
//  Created by elif uyar on 3.12.2026.
//

//kaydetmek (Book dizisi → JSON → UserDefaults)
//yüklemek (UserDefaults → JSON → Book dizisi)

import Foundation

final class UserDefaultsFavoritesStore: FavoritesStore{
    
    private let defaults: UserDefaults
    private let key = "favorite_books"
    
    private(set) var favorites: [Book] = []
    
    init(defaults: UserDefaults = .standard) {
            self.defaults = defaults
            load()
        }
    
    func isFavorite(id: String) -> Bool {
        favorites.contains { $0.id == id }
    }
    func add(_ book: Book) {
            guard !isFavorite(id: book.id) else { return }
            favorites.append(book)
            save()
        }
    
    func remove(id: String) {
            favorites.removeAll { $0.id == id }
            save()
        }
    
    private func load() {
            guard let data = defaults.data(forKey: key),let books = try? JSONDecoder().decode([Book].self, from: data) else { return }
            favorites = books
        }

        private func save() {
            guard let data = try? JSONEncoder().encode(favorites) else { return }
            defaults.set(data, forKey: key)
        }
}
