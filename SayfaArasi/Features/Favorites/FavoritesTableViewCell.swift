//
//  Untitled.swift
//  SayfaArasi
//
//  Created by elif uyar on 3.12.2026.
//
import UIKit

final class FavoriteTableViewCell: UITableViewCell {

    static let reuseIdentifier = "FavoriteTableViewCell"

    private let coverImageView = UIImageView()
    private let titleLabel = UILabel()
    private let authorLabel = UILabel()
    private let textStack = UIStackView()

    private var imageTask: Task<Void, Never>?
    private var currentURL: URL?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        backgroundColor = .clear
        accessoryType = .disclosureIndicator

        coverImageView.contentMode = .scaleAspectFill
        coverImageView.clipsToBounds = true
        coverImageView.layer.cornerRadius = 6
        coverImageView.tintColor = .secondaryLabel
        coverImageView.image = UIImage(systemName: "book.closed")

        titleLabel.font = AppTypography.body
        titleLabel.textColor = AppColors.primaryText
        titleLabel.numberOfLines = 2

        authorLabel.font = AppTypography.caption
        authorLabel.textColor = .secondaryLabel

        textStack.axis = .vertical
        textStack.spacing = 4
        textStack.addArrangedSubview(titleLabel)
        textStack.addArrangedSubview(authorLabel)

        contentView.addSubview(coverImageView)
        contentView.addSubview(textStack)

        coverImageView.translatesAutoresizingMaskIntoConstraints = false
        textStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            coverImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            coverImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            coverImageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
            coverImageView.widthAnchor.constraint(equalToConstant: 50),
            coverImageView.heightAnchor.constraint(equalToConstant: 75),

            textStack.leadingAnchor.constraint(equalTo: coverImageView.trailingAnchor, constant: 12),
            textStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            textStack.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }

    func configure(book: Book, imageLoader: ImageLoader) {
        titleLabel.text = book.title
        authorLabel.text = book.authors.isEmpty ? Localization.text("book.anonymous") : book.authors.joined(separator: ", ")
        loadCover(from: book.coverURL, using: imageLoader)
    }

    private func loadCover(from url: URL?, using imageLoader: ImageLoader) {
        guard let url else { return }
        currentURL = url
        imageTask = Task { [weak self] in
            guard let image = await imageLoader.image(for: url) else { return }
            guard !Task.isCancelled, self?.currentURL == url else { return }
            self?.coverImageView.image = image
        }
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        imageTask?.cancel()
        imageTask = nil
        currentURL = nil
        titleLabel.text = nil
        authorLabel.text = nil
        coverImageView.image = UIImage(systemName: "book.closed")
    }
}
