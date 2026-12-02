//
//  BookRepository.swift
//  SayfaArasi
//
//  Created by elif uyar on 1.12.2026.
//

import Foundation

protocol BookRepository{
    func searchBooks(query: String, startIndex: Int) async throws -> [Book]
    
    func fetchBook(id: String) async throws -> Book
}
