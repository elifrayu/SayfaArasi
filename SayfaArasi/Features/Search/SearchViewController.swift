//
//  SearchViewController.swift
//  SayfaArasi
//
//  Created by elif uyar on 24.11.2026.
//
import UIKit

final class SearchViewController: UIViewController {

    var onBookSelected: ((String) -> Void)?

    private let viewModel: SearchViewModel
    private let imageLoader: ImageLoader

    private let searchBar = UISearchBar()
    private let recentScrollView = UIScrollView()
    private let recentStack = UIStackView()
    private lazy var recentHeight = recentScrollView.heightAnchor.constraint(equalToConstant: 0)
    private let layout = UICollectionViewFlowLayout()
    private lazy var collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private let errorView = ErrorStateView()

    private var isLoadingNextPage = false
    private weak var footerView: LoadingFooterView?

    init(viewModel: SearchViewModel, imageLoader: ImageLoader) {
        self.viewModel = viewModel
        self.imageLoader = imageLoader
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppColors.background
        title = Localization.text("search.title")
        setupSearchBar()
        setupCollectionView()
        setupStateViews()
        setupRecentSearches()
        setupConstraints()
        showRecentSearches()
        bindViewModel()
        viewModel.retry()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        searchBar.becomeFirstResponder()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let spacing = layout.minimumInteritemSpacing
        let itemWidth = floor((collectionView.bounds.width - spacing) / 2)
        layout.itemSize = CGSize(width: itemWidth, height: 260)
    }

    // MARK: - Setup
    private func setupSearchBar() {
        searchBar.placeholder = Localization.text("search.placeholder")
        searchBar.searchBarStyle = .minimal
        searchBar.delegate = self
        view.addSubview(searchBar)
    }

    private func setupRecentSearches() {
        recentScrollView.showsHorizontalScrollIndicator = false
        recentStack.spacing = 8
        view.addSubview(recentScrollView)
        recentScrollView.addSubview(recentStack)
    }

    private func showRecentSearches() {
        // eski butonları temizle
        recentStack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        // her kelime için bir buton
        for word in viewModel.recentSearches {
            let button = UIButton(configuration: .gray(), primaryAction: UIAction(title: word) { [weak self] _ in
                self?.searchBar.text = word
                self?.searchBar.resignFirstResponder()
                self?.viewModel.search(text: word)
            })
            recentStack.addArrangedSubview(button)
        }
        // kelime yoksa yer kaplamasın
        recentHeight.constant = viewModel.recentSearches.isEmpty ? 0 : 36
    }

    private func setupCollectionView() {
        layout.scrollDirection = .vertical
        layout.minimumInteritemSpacing = 16
        layout.minimumLineSpacing = 24
        layout.footerReferenceSize = CGSize(width: 0, height: 50)

        collectionView.backgroundColor = .clear
        collectionView.keyboardDismissMode = .onDrag
        collectionView.register(BookCollectionViewCell.self,
                                forCellWithReuseIdentifier: BookCollectionViewCell.reuseIdentifier)
        collectionView.register(LoadingFooterView.self,
                                forSupplementaryViewOfKind: UICollectionView.elementKindSectionFooter,
                                withReuseIdentifier: LoadingFooterView.reuseIdentifier)
        collectionView.dataSource = self
        collectionView.delegate = self
        view.addSubview(collectionView)
    }

    private func setupStateViews() {
        activityIndicator.hidesWhenStopped = true
        view.addSubview(activityIndicator)

        errorView.isHidden = true
        errorView.onRetry = { [weak self] in
            self?.viewModel.retry()
        }
        view.addSubview(errorView)
    }

    private func setupConstraints() {
        [searchBar, recentScrollView, recentStack, collectionView, activityIndicator, errorView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            recentScrollView.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 8),
            recentScrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            recentScrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            recentHeight,

            recentStack.topAnchor.constraint(equalTo: recentScrollView.contentLayoutGuide.topAnchor),
            recentStack.bottomAnchor.constraint(equalTo: recentScrollView.contentLayoutGuide.bottomAnchor),
            recentStack.leadingAnchor.constraint(equalTo: recentScrollView.contentLayoutGuide.leadingAnchor),
            recentStack.trailingAnchor.constraint(equalTo: recentScrollView.contentLayoutGuide.trailingAnchor),
            recentStack.heightAnchor.constraint(equalTo: recentScrollView.frameLayoutGuide.heightAnchor),

            collectionView.topAnchor.constraint(equalTo: recentScrollView.bottomAnchor, constant: 12),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            collectionView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            activityIndicator.centerXAnchor.constraint(equalTo: collectionView.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: collectionView.centerYAnchor),

            errorView.topAnchor.constraint(equalTo: collectionView.topAnchor),
            errorView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            errorView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            errorView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }

    // MARK: - Binding
    private func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.render(state)
        }
    }

    private func render(_ state: SearchViewModel.State) {
        switch state {
        case .idle:
            break
        case .loading:
            errorView.isHidden = true
            activityIndicator.startAnimating()
        case .loaded:
            errorView.isHidden = true
            activityIndicator.stopAnimating()
            isLoadingNextPage = false
            footerView?.setLoading(false)
            collectionView.reloadData()
        case .loadingNextPage:
            isLoadingNextPage = true
            footerView?.setLoading(true)
        case .error(let message):
            activityIndicator.stopAnimating()
            isLoadingNextPage = false
            footerView?.setLoading(false)
            errorView.configure(message: message)
            errorView.isHidden = false
    
        }
    }
}

// MARK: - UISearchBarDelegate
extension SearchViewController: UISearchBarDelegate {

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        viewModel.search(text: searchText)       
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        viewModel.saveSearch(text: searchBar.text ?? "")
        showRecentSearches()
        searchBar.resignFirstResponder()
    }
}

// MARK: - UICollectionViewDataSource
extension SearchViewController: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        viewModel.books.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: BookCollectionViewCell.reuseIdentifier,
            for: indexPath
        ) as! BookCollectionViewCell
        cell.configure(book: viewModel.books[indexPath.item], imageLoader: imageLoader)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView,
                        viewForSupplementaryElementOfKind kind: String,
                        at indexPath: IndexPath) -> UICollectionReusableView {
        let footer = collectionView.dequeueReusableSupplementaryView(
            ofKind: kind,
            withReuseIdentifier: LoadingFooterView.reuseIdentifier,
            for: indexPath
        ) as! LoadingFooterView
        footer.setLoading(isLoadingNextPage)
        footerView = footer
        return footer
    }
}

// MARK: - UICollectionViewDelegate
extension SearchViewController: UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        onBookSelected?(viewModel.books[indexPath.item].id)
    }

    func collectionView(_ collectionView: UICollectionView,
                        willDisplay cell: UICollectionViewCell,
                        forItemAt indexPath: IndexPath) {
        if indexPath.item == viewModel.books.count - 1 {
            viewModel.loadNextPage()
        }
    }
}
