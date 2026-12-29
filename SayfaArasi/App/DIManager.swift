//
//  DIManager.swift
//  SayfaArasi
//
//  Created by elif uyar on 22.12.2026.
//
import Swinject

final class DIManager{
    //bir tane oluştur onu herkes kullansın
    static let shared = DIManager()
    private let container = Container()
    
    
    private init() {
        registerStores()
        registerNetwork()

    }
    
    private func registerStores() {
        container.register(FavoritesStore.self) { _ in
            UserDefaultsFavoritesStore()
        }
        .inObjectScope(.container)
        
        container.register(SettingsStore.self) { _ in
            UserDefaultsSettingsStore()
        }
        .inObjectScope(.container) //bir kere oluştur, hep onu ver. kutuda hep sakla.
        
        container.register(RecentSearchesStore.self) { _ in
            UserDefaultsRecentSearchesStore()
        }
        .inObjectScope(.container)
    }
    //repository için
    private func registerNetwork() {
        container.register(APIClient.self) { _ in
            APIClient()
        }
        .inObjectScope(.container)

        container.register(BookRepository.self) { r in
            GoogleBooksRepository(apiClient: r.resolve(APIClient.self)!)
        }
        .inObjectScope(.container)
        
        container.register(ImageLoader.self){_ in
            ImageLoader()
        }
        .inObjectScope(.container)
    }
    
    func resolve<T>(_ type: T.Type) -> T {
        guard let object = container.resolve(type) else {
            fatalError("\(type) DIManager'a kaydedilmemiş")
        }
        return object
    }
}

