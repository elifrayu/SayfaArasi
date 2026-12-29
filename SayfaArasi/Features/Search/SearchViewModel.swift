//
//  SearchViewModel.swift
//  SayfaArasi
//
//  Created by elif uyar on 24.11.2026.
//

import Foundation

final class SearchViewModel {
    enum State{
        case idle
        case loading
        case loaded
        case loadingNextPage
        case error(String)
    }
    
    var onStateChange: ((State) -> Void)?
    private(set) var books: [Book] = []
    private(set) var state: State = .idle {
        didSet { onStateChange?(state) }
    }
    private let repository: BookRepository
    private let defaultQuery = "subject:fiction"
    private let debounceDelay: Duration = .milliseconds(500)

    private var currentQuery = ""
    private var nextStartIndex = 0
    private var hasMorePages = true
    private var isLoadingNextPage = false
    private var searchTask: Task<Void, Never>?
    
    private let recentSearchesStore: RecentSearchesStore

    init(repository: BookRepository, recentSearchesStore: RecentSearchesStore) {
        self.repository = repository
        self.recentSearchesStore = recentSearchesStore
    }
    
    var recentSearches: [String] {
        recentSearchesStore.searches
    }

    func saveSearch(text: String) {
        recentSearchesStore.add(text)
        print("son aramalar:", recentSearches) 
    }
    
    func search(text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        let query = trimmed.isEmpty ? defaultQuery : trimmed
        //let query = trimmed.isEmpty ? defaultQuery : "inauthor:" + trimmed

        searchTask?.cancel()
        searchTask = Task { [weak self] in
        try? await Task.sleep(for: self?.debounceDelay ?? .milliseconds(500))
        guard !Task.isCancelled else { return }
           await self?.performSearch(query: query)
            }
        }
    func retry() {
        searchTask?.cancel()
        let query = currentQuery.isEmpty ? defaultQuery : currentQuery
        searchTask = Task { [weak self] in
           await self?.performSearch(query: query)
            }
        }
    private func performSearch(query: String) async {
        currentQuery = query
        nextStartIndex = 0
        hasMorePages = true
        state = .loading
            do {
                let newBooks = try await repository.searchBooks(query: query, startIndex: 0)
                guard !Task.isCancelled else { return }
                books = newBooks
                nextStartIndex = newBooks.count
                hasMorePages = newBooks.count == Endpoint.pageSize
                state = .loaded
            } catch {
                guard !Task.isCancelled else { return }
                state = .error(Localization.text("library.error"))
            }
        }

    func loadNextPage() {
        guard !isLoadingNextPage, hasMorePages else { return }
        isLoadingNextPage = true
        state = .loadingNextPage
        let query = currentQuery
        Task {
            defer { isLoadingNextPage = false }
            do {
                let newBooks = try await repository.searchBooks(query: query, startIndex: nextStartIndex)
                guard query == currentQuery else { return }
                books.append(contentsOf: newBooks)
                nextStartIndex += newBooks.count
                hasMorePages = newBooks.count == Endpoint.pageSize
                state = .loaded
                } catch {
                    state = .loaded
                }
            }
        }
    
}
