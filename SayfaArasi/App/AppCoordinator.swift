//
//  AppCoordinator.swift
//  SayfaArasi
//
//  Created by elif uyar on 24.11.2026.
//

import UIKit

final class AppCoordinator {
    
    private let window: UIWindow
    private let libraryNav = UINavigationController()
    private let profileNav = UINavigationController()
    
    //private let repository: BookRepository = GoogleBooksRepository(apiClient: APIClient())
    private let repository = DIManager.shared.resolve(BookRepository.self)
    //private let favoritesStore: FavoritesStore = UserDefaultsFavoritesStore()
    private let favoritesStore = DIManager.shared.resolve(FavoritesStore.self)
    //private let settingsStore: SettingsStore = UserDefaultsSettingsStore()
    private let settingsStore = DIManager.shared.resolve(SettingsStore.self)
    
    private let imageLoader = DIManager.shared.resolve(ImageLoader.self)
    private let recentSearchesStore = DIManager.shared.resolve(RecentSearchesStore.self)
    init(window: UIWindow) {
        self.window = window
    }
    
    private func applyTheme() {
        window.overrideUserInterfaceStyle = settingsStore.isDarkMode ? .dark : .light
    }
    func start(selectedTab: Int = 0, animated: Bool = false) {
        Localization.changeLanguage(to: settingsStore.language)
        applyTheme()
        setupLibrary()
        setupProfile()
        setupTabBar(selectedTab: selectedTab, animated: animated)
    }
    
    private func setupLibrary() {
        
        let viewModel = LibraryViewModel(repository: repository)
        
        let libraryVC = LibraryViewController(
            viewModel: viewModel,
            imageLoader: imageLoader
        )
        libraryVC.onSearchTapped = { [weak self] in
            self?.showSearch()
        }
        libraryVC.onBookSelected = { [weak self] id in
            guard let self else { return }
            self.showBookDetail(id: id, on: self.libraryNav)
        }
        libraryNav.setViewControllers(
            [libraryVC],
            animated: false
        )
        
        libraryNav.tabBarItem = UITabBarItem(
            title: Localization.text("tab.library"),
            image: UIImage(systemName: "books.vertical"),
            tag: 0
        )
    }
    
    private func setupProfile() {
        
        let profileVC = ProfileViewController(favoritesStore: favoritesStore, isDarkMode: settingsStore.isDarkMode,language: settingsStore.language)
        
        profileVC.onFavoritesTapped = { [weak self] in
            self?.showFavorites()
        }
        
        profileVC.onLanguageChanged = { [weak self] code in
            guard let self else { return }
            self.settingsStore.language = code
            self.start(selectedTab: 1, animated: true)
        }
        
        profileVC.onThemeChanged = { [weak self] isDark in
            guard let self else { return }
            self.settingsStore.isDarkMode = isDark
            self.applyTheme()
        }
        
        profileNav.setViewControllers(
            [profileVC],
            animated: false
        )
        
        profileNav.tabBarItem = UITabBarItem(
            title: Localization.text("tab.profile"),
            image: UIImage(systemName: "person"),
            tag: 1
        )
        
        
    }
    private func setupTabBar(selectedTab: Int, animated: Bool) {
        let tabBarController = UITabBarController()
        
        tabBarController.viewControllers = [
            libraryNav,
            profileNav
        ]
        
        tabBarController.tabBar.tintColor = AppColors.tabBarSelected
        
        tabBarController.tabBar.unselectedItemTintColor =
        AppColors.tabBarUnselected
        tabBarController.selectedIndex = selectedTab
        
        if animated {
            UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve) {
                self.window.rootViewController = tabBarController
            }
        } else {
            window.rootViewController = tabBarController
            window.makeKeyAndVisible()
        }
        
    }
    
    private func showSearch(){
        let viewModel = SearchViewModel(repository: repository, recentSearchesStore: recentSearchesStore)
        let searchVC = SearchViewController(viewModel: viewModel, imageLoader: imageLoader)
        
        searchVC.onBookSelected = { [weak self] id in
            guard let self else { return }
            self.showBookDetail(id: id, on: self.libraryNav)
        }
        
        libraryNav.pushViewController(searchVC, animated: true)
    }
    
    private func showBookDetail(id: String, on nav: UINavigationController) {
        let viewModel = BookDetailViewModel(repository: repository,favoritesStore: favoritesStore, bookID: id)
        let detailVC = BookDetailViewController(viewModel: viewModel, imageLoader: imageLoader)
        nav.pushViewController(detailVC, animated: true)
    }
    
    private func showFavorites() {
        let viewModel = FavoritesViewModel(favoritesStore: favoritesStore)
        let favoritesVC = FavoritesViewController(viewModel: viewModel, imageLoader: imageLoader)
        
        favoritesVC.onBookSelected = { [weak self] id in
            guard let self else { return }
            self.showBookDetail(id: id, on: self.profileNav)
        }
        
        profileNav.pushViewController(favoritesVC, animated: true)
    }
    
}

