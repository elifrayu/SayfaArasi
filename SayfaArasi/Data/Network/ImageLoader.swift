//
//  ImageLoader.swift
//  SayfaArasi
//
//  Created by elif uyar on 22.12.2026.
//

import UIKit

final class ImageLoader {

    private let session: URLSession
    private let cache = NSCache<NSURL, UIImage>()
    
    init(session: URLSession = .shared) {
        self.session = session
    }
    // google imgtk kodunu her istekte değiştiriyor, etikette kullanmıyoruz
    private func cacheKey(for url: URL) -> NSURL {
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        components?.queryItems?.removeAll { $0.name == "imgtk" }
        return (components?.url ?? url) as NSURL
    }
    
    func image(for url: URL) async -> UIImage? {
        let key = cacheKey(for: url)
        if let cached = cache.object(forKey: key){
            print("cache den geldi")
            return cached
        }
        guard let (data, _) = try? await session.data(from: url),
              let image = UIImage(data: data) else { return nil }
        
        cache.setObject(image, forKey: key)
        print("internetten indi")
        return image
    }
}
