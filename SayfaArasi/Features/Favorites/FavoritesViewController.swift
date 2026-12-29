//
//  FavoritesViewController.swift
//  SayfaArasi
//
//  Created by elif uyar on 24.11.2026.
//
import UIKit

final class FavoritesViewController: UIViewController {

    var onBookSelected: ((String) -> Void)?

    private let viewModel: FavoritesViewModel
    private let imageLoader: ImageLoader
    private let tableView = UITableView()
    private let emptyLabel = UILabel()

    init(viewModel: FavoritesViewModel, imageLoader: ImageLoader) {
        self.viewModel = viewModel
        self.imageLoader = imageLoader
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = Localization.text("favorites.title")
        view.backgroundColor = AppColors.background
        setupTableView()
        setupEmptyLabel()
        bindViewModel()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.load()
    }

    private func setupTableView() {
        tableView.backgroundColor = .clear
        tableView.register(FavoriteTableViewCell.self, forCellReuseIdentifier: FavoriteTableViewCell.reuseIdentifier)
        tableView.dataSource = self
        tableView.delegate = self

        view.addSubview(tableView)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupEmptyLabel() {
        emptyLabel.text = Localization.text("favorites.empty")
        emptyLabel.font = AppTypography.body
        emptyLabel.textColor = .secondaryLabel
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 0
        tableView.backgroundView = emptyLabel
    }

    private func bindViewModel() {
        viewModel.onChange = { [weak self] in
            self?.render()
        }
    }

    private func render() {
        emptyLabel.isHidden = !viewModel.isEmpty
        tableView.reloadData()
    }
}

extension FavoritesViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.books.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: FavoriteTableViewCell.reuseIdentifier,
            for: indexPath
        ) as! FavoriteTableViewCell
        cell.configure(book: viewModel.books[indexPath.row], imageLoader: imageLoader)
        return cell
    }
}

extension FavoritesViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        onBookSelected?(viewModel.books[indexPath.row].id)
    }

    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let delete = UIContextualAction(style: .destructive, title: Localization.text("favorites.delete")) { [weak self] _, _, completion in
            guard let self else { return }
            self.viewModel.remove(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .automatic)
            self.emptyLabel.isHidden = !self.viewModel.isEmpty
            completion(true)
        }
        return UISwipeActionsConfiguration(actions: [delete])
    }
}
