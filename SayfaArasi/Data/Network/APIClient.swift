//
//  APIClient.swift
//  SayfaArasi
//
//  Created by elif uyar on 1.12.2026.
//

import Foundation


enum NetworkError: Error{
    case invalidURL
    case httpError(statusCode: Int)
    case decodingFailed
}

final class APIClient{
    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        // Url yi alalım
        guard let url = endpoint.url else{
            throw NetworkError.invalidURL
        }
        
        // isteği gönderme ve cevap bekleme
        let(data, response) = try await URLSession.shared.data(from: url)
        
        //kontrol
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            let statusCode = (response as? HTTPURLResponse)?.statusCode ?? -1
            throw NetworkError.httpError(statusCode: statusCode)
        }
        
        //json'u decode etme
        do{
            return try JSONDecoder().decode(T.self, from: data)
        }catch{
            throw NetworkError.decodingFailed
        }
        
        }
}
