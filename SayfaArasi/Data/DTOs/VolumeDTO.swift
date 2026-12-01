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
}

extension VolumeDTO{
    
    //kapak adresini https e çeviriyorum
    private var coverURL: URL?{
        guard let thumbnail = volumeInfo.imageLinks?.thumbnail else {
                    return nil
                }
        let secureString = thumbnail.replacingOccurrences(of: "http://", with: "https://")
        return URL(string: secureString)
    }
    func toDomain() -> Book {
        Book(
            id: id,
            title: volumeInfo.title ?? "Başlıksız",
            authors: volumeInfo.authors ?? [],
            coverURL: coverURL,
            description: volumeInfo.description
            )
    }
}
