//
//  ProfileViewController.swift
//  SayfaArasi
//
//  Created by elif uyar on 24.11.2026.
//

import UIKit

final class ProfileViewController : UIViewController {
    
    private let scrollView = UIScrollView()
    private let contentStackView = UIStackView()
    
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let headerStackView = UIStackView()
    
    private let favoritesCardView = UIView()
    private let favoritesTitleLabel = UILabel()
    private let favoritesCountLabel = UILabel()
    private let favoritesChevronImageView = UIImageView()
    private let favoritesStackView = UIStackView()
    
    private let preferencesTitleLabel = UILabel()
    private let preferencesStackView = UIStackView()

    private let languageRowStackView = UIStackView()
    private let languageTextStackView = UIStackView()

    private let languageIconImageView = UIImageView()
    private let languageTitleLabel = UILabel()
    private let languageSubtitleLabel = UILabel()
    
    private let languageSegmentedControl = UISegmentedControl(
        items: ["TR","EN"]
    )
    
    private let appearanceRowStackView = UIStackView()
    private let appearanceTextStackView = UIStackView()

    private let appearanceIconImageView = UIImageView()
    private let appearanceTitleLabel = UILabel()
    private let appearanceSubtitleLabel = UILabel()

    var onFavoritesTapped: (() -> Void)?
    private let favoritesStore: FavoritesStore
    
    private let appearanceSwitch = UISwitch()
    var onThemeChanged: ((Bool) -> Void)?
    private let initialDarkMode: Bool
    
    init(favoritesStore: FavoritesStore, isDarkMode: Bool, language: String) {
        self.favoritesStore = favoritesStore
        self.initialDarkMode = isDarkMode
        self.initialLanguage = language
        super.init(nibName: nil, bundle: nil)
    }
    
    var onLanguageChanged: ((String) -> Void)?
    private let initialLanguage: String
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupScrollView()
        setupStackView()
        setupHeader()
        
        setupFavoritesLabels()
        setupFavoritesStackView()
        setupFavoritesCard()
        
        setupPreferences()
        setupLanguageComponents()
        setupLanguageStackViews()
        
        setupAppearanceComponents()
        setupAppearanceStackViews()
        
        setupConstraints()
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        favoritesCountLabel.text = String(format: Localization.text("profile.bookCount"), favoritesStore.favorites.count)
    }
    private func setupUI(){
        view.backgroundColor = AppColors.background
    }
    
    private func setupScrollView(){
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)
    }
    private func setupStackView(){
        contentStackView.axis = .vertical
        contentStackView.spacing = 24
        contentStackView.alignment = .fill
        contentStackView.distribution = .fill
        // scroll viewın içerisine ekledim
        scrollView.addSubview(contentStackView)
    }
    
    private func setupConstraints(){
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStackView.translatesAutoresizingMaskIntoConstraints = false
        
        favoritesStackView.translatesAutoresizingMaskIntoConstraints = false
        favoritesChevronImageView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
                scrollView.topAnchor.constraint(
                    equalTo: view.safeAreaLayoutGuide.topAnchor
                ),
                scrollView.leadingAnchor.constraint(
                    equalTo: view.leadingAnchor
                ),
                scrollView.trailingAnchor.constraint(
                    equalTo: view.trailingAnchor
                ),
                scrollView.bottomAnchor.constraint(
                    equalTo: view.safeAreaLayoutGuide.bottomAnchor
                ),
                contentStackView.topAnchor.constraint(
                    equalTo: scrollView.contentLayoutGuide.topAnchor,
                    constant: 24
                ),
                contentStackView.leadingAnchor.constraint(
                    equalTo: scrollView.contentLayoutGuide.leadingAnchor,
                    constant: 24
                ),
                contentStackView.trailingAnchor.constraint(
                    equalTo: scrollView.contentLayoutGuide.trailingAnchor,
                    constant: -24
                ),
                contentStackView.bottomAnchor.constraint(
                    equalTo: scrollView.contentLayoutGuide.bottomAnchor,
                    constant: -24
                ),
                contentStackView.widthAnchor.constraint(
                    equalTo: scrollView.frameLayoutGuide.widthAnchor,
                    constant: -48
                ),
                favoritesCardView.heightAnchor.constraint(equalToConstant: 200),
                
                favoritesStackView.topAnchor.constraint(
                    equalTo: favoritesCardView.topAnchor, constant: 24
                ),
                favoritesStackView.leadingAnchor.constraint(
                    equalTo: favoritesCardView.leadingAnchor, constant: 24
                ),
                favoritesChevronImageView.trailingAnchor.constraint(
                    equalTo: favoritesCardView.trailingAnchor, constant: -24
                ),
                favoritesChevronImageView.centerYAnchor.constraint(
                    equalTo: favoritesStackView.centerYAnchor
                ),
                favoritesChevronImageView.widthAnchor.constraint(equalToConstant: 16),
                favoritesChevronImageView.heightAnchor.constraint(equalToConstant: 20),

                favoritesStackView.trailingAnchor.constraint(
                    lessThanOrEqualTo: favoritesChevronImageView.leadingAnchor,
                    constant: -12
                ),
                languageIconImageView.widthAnchor.constraint(equalToConstant: 24),
                languageIconImageView.heightAnchor.constraint(equalToConstant: 24),

                languageSegmentedControl.widthAnchor.constraint(equalToConstant: 100),
                
                appearanceIconImageView.widthAnchor.constraint(equalToConstant: 24),
                appearanceIconImageView.heightAnchor.constraint(equalToConstant: 24)

            ])
    }
    private func setupHeader() {
        titleLabel.text = Localization.text("tab.profile")
        titleLabel.font = AppTypography.largeTitle
        titleLabel.textColor = AppColors.primaryText

        subtitleLabel.text = Localization.text("profile.subtitle")
        subtitleLabel.font = AppTypography.body
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.numberOfLines = 0

        headerStackView.axis = .vertical
        headerStackView.spacing = 8
        headerStackView.alignment = .leading

        headerStackView.addArrangedSubview(titleLabel)
        headerStackView.addArrangedSubview(subtitleLabel)

        contentStackView.addArrangedSubview(headerStackView)
    }
    
    private func setupFavoritesCard() {
        favoritesCardView.backgroundColor = UIColor(
            red: 0.21,
            green: 0.35,
            blue: 0.29,
            alpha: 1.0
        )
        let tap = UITapGestureRecognizer(target: self, action: #selector(favoritesCardTapped))
        favoritesCardView.addGestureRecognizer(tap)
        
        favoritesCardView.layer.cornerRadius = 20
        contentStackView.addArrangedSubview(favoritesCardView)
       
    }
    private func setupFavoritesLabels() {
        favoritesTitleLabel.text = Localization.text("favorites.title")
        favoritesTitleLabel.font = AppTypography.title
        favoritesTitleLabel.textColor = .white

        favoritesCountLabel.font = AppTypography.body
        favoritesCountLabel.textColor = .white

        favoritesChevronImageView.image = UIImage(systemName: "chevron.right")
        favoritesChevronImageView.tintColor = .white
        favoritesChevronImageView.contentMode = .scaleAspectFit
    }
    private func setupFavoritesStackView() {
        favoritesStackView.axis = .vertical
        favoritesStackView.spacing = 8
        favoritesStackView.alignment = .leading

        favoritesStackView.addArrangedSubview(favoritesTitleLabel)
        favoritesStackView.addArrangedSubview(favoritesCountLabel)

        favoritesCardView.addSubview(favoritesStackView)
        favoritesCardView.addSubview(favoritesChevronImageView)
    }
    private func setupPreferences() {
        preferencesTitleLabel.text = Localization.text("profile.preferences")
        preferencesTitleLabel.font = AppTypography.caption
        preferencesTitleLabel.textColor = .secondaryLabel

        preferencesStackView.axis = .vertical
        preferencesStackView.spacing = 16
        preferencesStackView.alignment = .fill

        contentStackView.addArrangedSubview(preferencesTitleLabel)
        contentStackView.addArrangedSubview(preferencesStackView)
    }
    private func setupLanguageComponents(){
        languageIconImageView.image = UIImage(systemName: "globe")
        languageIconImageView.tintColor = AppColors.primaryText
        languageIconImageView.contentMode = .scaleAspectFit

        languageTitleLabel.text = Localization.text("profile.language")
        languageTitleLabel.font = AppTypography.body
        languageTitleLabel.textColor = AppColors.primaryText

        languageSubtitleLabel.text = Localization.text("profile.languageSubtitle")
        languageSubtitleLabel.font = AppTypography.caption
        languageSubtitleLabel.textColor = .secondaryLabel

        languageSegmentedControl.selectedSegmentIndex = initialLanguage == "en" ? 1 : 0
        languageSegmentedControl.addTarget(self, action: #selector(languageChanged), for: .valueChanged)
    }
    private func setupLanguageStackViews() {
        languageTextStackView.axis = .vertical
        languageTextStackView.spacing = 4
        languageTextStackView.alignment = .leading

        languageTextStackView.addArrangedSubview(languageTitleLabel)
        languageTextStackView.addArrangedSubview(languageSubtitleLabel)

        languageRowStackView.axis = .horizontal
        languageRowStackView.spacing = 12
        languageRowStackView.alignment = .center

        languageRowStackView.addArrangedSubview(languageIconImageView)
        languageRowStackView.addArrangedSubview(languageTextStackView)
        languageRowStackView.addArrangedSubview(languageSegmentedControl)

        preferencesStackView.addArrangedSubview(languageRowStackView)
    }
    private func setupAppearanceComponents(){
        appearanceIconImageView.image = UIImage( systemName: "circle.lefthalf.filled")
        appearanceIconImageView.tintColor = AppColors.primaryText
        appearanceIconImageView.contentMode = .scaleAspectFit
        
        appearanceTitleLabel.text = Localization.text("profile.theme")
        appearanceTitleLabel.font = AppTypography.body
        appearanceTitleLabel.textColor = AppColors.primaryText
        
        appearanceSubtitleLabel.text = Localization.text("profile.themeSubtitle")
        appearanceSubtitleLabel.font = AppTypography.caption
        appearanceSubtitleLabel.textColor = .secondaryLabel
        
        appearanceSwitch.isOn = initialDarkMode
        appearanceSwitch.onTintColor = AppColors.primaryText
        appearanceSwitch.addTarget(self, action: #selector(themeSwitchChanged), for: .valueChanged)
    }
    private func setupAppearanceStackViews(){
        appearanceTextStackView.axis = .vertical
        appearanceTextStackView.spacing = 4
        appearanceTextStackView.alignment = .leading
        
        appearanceTextStackView.addArrangedSubview(appearanceTitleLabel)
        appearanceTextStackView.addArrangedSubview(appearanceSubtitleLabel)
        
        appearanceRowStackView.axis = .horizontal
        appearanceRowStackView.spacing = 12
        appearanceRowStackView.alignment = .center
        
        appearanceRowStackView.addArrangedSubview(appearanceIconImageView)
        appearanceRowStackView.addArrangedSubview(appearanceTextStackView)
        appearanceRowStackView.addArrangedSubview(appearanceSwitch)
        
        preferencesStackView.addArrangedSubview(appearanceRowStackView)
    }
    @objc private func favoritesCardTapped() {
        onFavoritesTapped?()
    }
    @objc private func themeSwitchChanged() {
        onThemeChanged?(appearanceSwitch.isOn)
    }
    @objc private func languageChanged() {
        let code = languageSegmentedControl.selectedSegmentIndex == 1 ? "en" : "tr"
        onLanguageChanged?(code)
    }
}
