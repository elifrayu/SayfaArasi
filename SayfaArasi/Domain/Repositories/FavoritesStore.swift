//
//  FavoritesStore.swift
//  SayfaArasi
//
//  Created by elif uyar on 3.12.2026.
//

import Foundation

protocol FavoritesStore {
    //get ile dışarıdan okunabilir
    var favorites: [Book] { get }
    func isFavorite(id: String)-> Bool
    func add(_ book: Book)
    func remove(id: String)
}
