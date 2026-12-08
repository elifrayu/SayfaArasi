//
//  Book.swift
//  SayfaArasi
//
//  Created by elif uyar on 25.11.2026.
//

import Foundation

struct Book: Codable{
    let id: String
    let title: String
    let authors: [String]
    let coverURL: URL?
    let largeCoverURL: URL?
    let description: String?
    let publisher: String?
    let publishedDate: String?
    let pageCount: Int?
    let categories: [String]?
}
