//
//  VolumeDTO.swift
//  SayfaArasi
//
//  Created by elif uyar on 1.12.2026.
//

import Foundation

struct VolumesResponseDTO: Decodable {
    //toplam sonuç sayısı
    let totalItems: Int
    let items: [VolumeDTO]?
}

//tek bir kitap
struct VolumeDTO: Decodable{
    let id: String
    //kitabın bilgileri ama aşağıda
    let volumeInfo: VolumeInfoDTO
}
//kitap bilgileri
struct VolumeInfoDTO: Decodable{
    let title: String?
    let authors: [String]?
    let description: String?
    
    let imageLinks: ImageLinksDTO?
    let publisher: String?
    let publishedDate: String?
    let pageCount: Int?
    let categories: [String]?
    let averageRating: Double?
}
//kapak görselleri linki
struct ImageLinksDTO: Decodable{
    let smallThumbnail: String?
    let thumbnail: String?
    let small: String?
    let medium: String?
    let large: String?
    let extraLarge: String?
    var largestURLString: String?{
        extraLarge ?? large ?? medium ?? small ?? thumbnail
    }
}

extension VolumeDTO{
    
    //kapak adresini https e çeviriyorum
    private func secureURL(from string: String?) -> URL?{
        guard let string else { return nil}
        let secureString = string.replacingOccurrences(of: "http://", with: "https://")
        return URL(string: secureString)
        
    }
    func toDomain() -> Book {
        Book(
            id: id,
            title: volumeInfo.title ?? Localization.text("book.untitled"),
            authors: volumeInfo.authors ?? [],
            coverURL: secureURL(from: volumeInfo.imageLinks?.thumbnail),
            largeCoverURL: secureURL(from: volumeInfo.imageLinks?.largestURLString),
            description: volumeInfo.description?.strippingHTML,
            publisher: volumeInfo.publisher,
            publishedDate: volumeInfo.publishedDate,
            pageCount: volumeInfo.pageCount,
            categories: mainCategories(from: volumeInfo.categories)
            )
    }
    private func mainCategories(from categories: [String]?) -> [String]? {
        guard let categories else { return nil }
        var result: [String] = []
        for category in categories {
            let main = category
                .components(separatedBy: "/")
                .first?
                .trimmingCharacters(in: .whitespaces) ?? ""
            if !main.isEmpty && !result.contains(main) {
                result.append(main)
            }
        }
        return result
    }
}
extension String {
    var strippingHTML: String {
        self
            .replacingOccurrences(of: "<br\\s*/?>", with: "\n", options: [.regularExpression, .caseInsensitive])
            .replacingOccurrences(of: "</p>", with: "\n\n", options: .caseInsensitive)
            .replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'")
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
