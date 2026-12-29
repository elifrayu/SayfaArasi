//
//  BookDetailViewModel.swift
//  SayfaArasi
//
//  Created by elif uyar on 24.11.2026.
//

import Foundation

final class BookDetailViewModel {

    enum State {
        case idle
        case loading
        case loaded
        case error(String)
    }

    var onStateChange: ((State) -> Void)?

    private(set) var book: Book?

    private(set) var state: State = .idle {
        didSet { onStateChange?(state) }
    }

    private let repository: BookRepository
    private let bookID: String
    
    private let favoritesStore: FavoritesStore
    
    var onFavoriteChange: ((Bool) -> Void)?

    init(repository: BookRepository,favoritesStore: FavoritesStore, bookID: String) {
        self.repository = repository
        self.favoritesStore = favoritesStore
        self.bookID = bookID
    }

    func loadBook() {
        state = .loading
        Task {
            do {
                book = try await repository.fetchBook(id: bookID)
                state = .loaded
            } catch {
                state = .error(Localization.text("detail.error"))
            }
        }
    }
    
    var isFavorite: Bool {
        favoritesStore.isFavorite(id: bookID)
    }

    func toggleFavorite() {
        guard let book else { return }
        if isFavorite {
            favoritesStore.remove(id: book.id)
        } else {
            favoritesStore.add(book)
        }
        onFavoriteChange?(isFavorite)
    }
}
