//
//  Endpoint.swift
//  SayfaArasi
//
//  Created by elif uyar on 1.12.2026.
//

import Foundation
enum Endpoint{
    //get, arama, sayfalama
    case search(query: String, startIndex: Int)
    //get kitap detayı
    case volume(id: String)
    
    static let pageSize = 20
    
    var url: URL?{
        var components = URLComponents()
        components.scheme = "https"
        components.host = "www.googleapis.com"
        components.path = path
        
        var items = queryItems
        //anahtar varsa ekle yoksa anahtarsız devam et
        if let apiKey = Self.apiKey{
            items.append(URLQueryItem(name: "key", value: apiKey))
                         }
        components.queryItems = items.isEmpty ? nil : items
        return components.url
    }
    //her endpoint yolu
    private var path: String{
        switch self {
        case .search:
            return "/books/v1/volumes"
        case .volume(let id):
            return "/books/v1/volumes/\(id)"
        }
    }
    
    private var queryItems: [URLQueryItem] {
            switch self {
            case .search(let query, let startIndex):
                return [
                    URLQueryItem(name: "q", value: query),
                    URLQueryItem(name: "startIndex", value: String(startIndex)),
                    URLQueryItem(name: "maxResults", value: String(Self.pageSize))
                ]
            case .volume:
                return []
            }
        }
    
    private static var apiKey: String? {
            let key = ProcessInfo.processInfo.environment["GOOGLE_BOOKS_API_KEY"]
            return (key?.isEmpty == false) ? key : nil
        }
}
