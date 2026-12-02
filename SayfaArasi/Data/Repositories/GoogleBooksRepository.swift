//
//  GoogleBookRepository.swift
//  SayfaArasi
//
//  Created by elif uyar on 1.12.2026.
//

import Foundation

final class GoogleBooksRepository: BookRepository {

    private let apiClient: APIClient

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    func searchBooks(query: String, startIndex: Int) async throws -> [Book] {
        let response: VolumesResponseDTO = try await apiClient.request(
            .search(query: query, startIndex: startIndex)
        )
        return response.items?.map { $0.toDomain() } ?? []
    }
    
    func fetchBook(id: String) async throws -> Book {
        let dto: VolumeDTO = try await apiClient.request(.volume(id: id))
        
        return dto.toDomain()
    }
}
