//
//  BookDetailViewController.swift
//  SayfaArasi
//
//  Created by elif uyar on 24.11.2026.
//

import UIKit

final class BookDetailViewController: UIViewController{
    
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let coverImageView = UIImageView()
    private let authorLabel = UILabel()
    private let favoriteButton = UIButton(type: .system)
    private let descriptionLabel = UILabel()
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private let infoStack = UIStackView()
    
    private let errorView = ErrorStateView()
    //dependincies
    private let viewModel: BookDetailViewModel
    
    init(viewModel: BookDetailViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppColors.background
        setupUI()
        bindViewModel()
        viewModel.loadBook()
    }
    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        configureViews()
        setupHierarchy()
        setupConstraints()
    }

    private func configureViews(){
        contentStack.axis = .vertical
        contentStack.spacing = 16
        contentStack.alignment = .fill

        coverImageView.contentMode = .scaleAspectFit
        coverImageView.image = UIImage(systemName: "book.closed")
        coverImageView.tintColor = .secondaryLabel

        authorLabel.font = AppTypography.body
        authorLabel.textColor = .secondaryLabel
        authorLabel.textAlignment = .center
        authorLabel.numberOfLines = 0

        var config = UIButton.Configuration.filled()
        config.title = Localization.text("detail.addFavorite")
        config.image = UIImage(systemName: "heart")
        config.imagePadding = 8
        config.baseBackgroundColor = AppColors.primaryText
        config.baseForegroundColor = AppColors.background
        config.cornerStyle = .large
        config.contentInsets = NSDirectionalEdgeInsets(top: 14, leading: 16, bottom: 14, trailing: 16)
        favoriteButton.configuration = config
        favoriteButton.addTarget(self, action: #selector(favoriteTapped), for: .touchUpInside)
        
        descriptionLabel.font = AppTypography.body
        descriptionLabel.textColor = AppColors.primaryText
        descriptionLabel.numberOfLines = 0

        activityIndicator.hidesWhenStopped = true
        
        infoStack.axis = .vertical
        infoStack.spacing = 8
    }
    //kim kimin içinde
    private func setupHierarchy(){
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)

        contentStack.addArrangedSubview(coverImageView)
        contentStack.addArrangedSubview(authorLabel)
        contentStack.addArrangedSubview(favoriteButton)
        contentStack.addArrangedSubview(infoStack)
        contentStack.addArrangedSubview(descriptionLabel)
        view.addSubview(activityIndicator)

        errorView.isHidden = true
        errorView.onRetry = { [weak self] in
            self?.viewModel.loadBook()
        }
        view.addSubview(errorView)
        view.addSubview(activityIndicator)
    }
    
    private func setupConstraints(){
        let padding: CGFloat = 24
        errorView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
               
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

                
            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: padding),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: padding),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -padding),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -padding),

            contentStack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -2 * padding),

                
            coverImageView.heightAnchor.constraint(equalToConstant: 320),

                
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),

            errorView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            errorView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            errorView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            errorView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
            ])
    }
    
    private func bindViewModel() {
            viewModel.onStateChange = { [weak self] state in
                self?.render(state)
            }
            viewModel.onFavoriteChange = { [weak self] isFavorite in
            self?.updateFavoriteButton(isFavorite: isFavorite)
            }
    }
    
    private func render(_ state: BookDetailViewModel.State) {
        switch state {
        case .idle:
            break
        case .loading:
            errorView.isHidden = true
            scrollView.isHidden = true
            activityIndicator.startAnimating()
        case .loaded:
            errorView.isHidden = true
            activityIndicator.stopAnimating()
            scrollView.isHidden = false
            if let book = viewModel.book {
                show(book)
            }
        case .error(let message):
            activityIndicator.stopAnimating()
            scrollView.isHidden = true
            errorView.configure(message: message)
            errorView.isHidden = false
        }
    }
    
    private func show(_ book: Book) {
        title = book.title
        authorLabel.text = book.authors.isEmpty ? Localization.text("book.anonymous") : book.authors.joined(separator: ", ")
        descriptionLabel.text = book.description ?? Localization.text("detail.noDescription")
        loadCover(large: book.largeCoverURL, fallback: book.coverURL)
        updateFavoriteButton(isFavorite: viewModel.isFavorite)
        showInfo(for: book)
    }
    
    private func loadCover(large: URL?, fallback: URL?) {
        Task { [weak self] in
            
            if let large, let image = await Self.downloadImage(from: large),
               image.size.height > image.size.width {
                self?.coverImageView.image = image
                return
            }
            
            if let fallback, let image = await Self.downloadImage(from: fallback) {
                self?.coverImageView.image = image
            }
        }
    }
    
    private static func downloadImage(from url: URL) async -> UIImage? {
        guard let (data, _) = try? await URLSession.shared.data(from: url) else { return nil }
        return UIImage(data: data)
    }
    @objc private func favoriteTapped() {
        viewModel.toggleFavorite()
    }

    private func updateFavoriteButton(isFavorite: Bool) {
        var config = favoriteButton.configuration
        config?.title = isFavorite ? Localization.text("detail.removeFavorite") : Localization.text("detail.addFavorite")
        config?.image = UIImage(systemName: isFavorite ? "heart.fill" : "heart")
        favoriteButton.configuration = config
    }
    private func makeInfoRow(title: String, value: String) -> UIView {
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = AppTypography.caption
        titleLabel.textColor = .secondaryLabel

        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = AppTypography.body
        valueLabel.textColor = AppColors.primaryText
        valueLabel.textAlignment = .right
        valueLabel.numberOfLines = 0

        let row = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
        row.axis = .horizontal
        row.spacing = 12
        titleLabel.setContentHuggingPriority(.required, for: .horizontal)
        return row
    }

    private func showInfo(for book: Book) {
        infoStack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        var rows: [(String, String)] = []
        if let publisher = book.publisher {
            rows.append((Localization.text("detail.publisher"), publisher))
        }
        if let date = book.publishedDate {
            rows.append((Localization.text("detail.publishedDate"), date))
        }
        if let pages = book.pageCount, pages > 0 {
            rows.append((Localization.text("detail.pageCount"), "\(pages)"))
        }
        if let categories = book.categories, !categories.isEmpty {
            rows.append((Localization.text("detail.categories"), categories.joined(separator: ", ")))
        }

        rows.forEach { title, value in
            infoStack.addArrangedSubview(makeInfoRow(title: title, value: value))
        }
        infoStack.isHidden = rows.isEmpty
    }
}
