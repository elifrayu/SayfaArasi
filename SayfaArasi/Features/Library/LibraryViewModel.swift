//
//  LibraryViewModel.swift
//  SayfaArasi
//
//  Created by elif uyar on 24.11.2026.
//

import Foundation

final class LibraryViewModel {
    
    enum State {
        case idle
        case loading
        case loaded
        case loadingNextPage
        case error(String)
    }
    
    //durum değişince haber veriyor
    var onStateChange: ((State) -> Void)?
    
    private(set) var books: [Book] = []
    
    private var isLoadingNextPage = false
    private var hasMorePages = true
    private var nextStartIndex = 0
    
    private(set) var state: State = .idle{
        didSet{onStateChange?(state)}
    }
    
    private let repository: BookRepository
    
    private let defaultQuery = "subject:fiction"
    
    init(repository: BookRepository){
        self.repository = repository
    }
    
    func loadBooks(){
        state = .loading
        hasMorePages = true
        nextStartIndex = 0
        Task{
            do{
                let newBooks = try await repository.searchBooks(query: defaultQuery, startIndex: 0)
                books = newBooks
                nextStartIndex = newBooks.count
                hasMorePages = newBooks.count == Endpoint.pageSize
            
                state = .loaded
                
            }
            catch{
                state = .error(Localization.text("library.error"))
            }
        }
    }
    
    func loadNextPage(){
        //zaten yükleme yapıyor muyum, getirelecek başka sayfa var mı
        guard !isLoadingNextPage, hasMorePages else { return }
        isLoadingNextPage = true
        state = .loadingNextPage
        
        Task{
            defer { isLoadingNextPage = false }
            do{
                let newBooks = try await repository.searchBooks(query: defaultQuery, startIndex: nextStartIndex)
                books.append(contentsOf: newBooks)
                //bir sonraki index 40 dan başlar
                nextStartIndex += newBooks.count                       // 20 + 20 = 40
                hasMorePages = newBooks.count == Endpoint.pageSize     // 20 == 20 → true
                
                state = .loaded
            }catch{
                print("❌ next page:", error)                       // ← buraya
                    state = .loaded
            }
        }
    }
    }

