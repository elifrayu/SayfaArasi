//
//  ErrorStateView.swift
//  SayfaArasi
//
//  Created by elif uyar on 8.12.2026.
//

import UIKit

final class ErrorStateView: UIView{
    var onRetry: (() -> Void)?

    private let iconImageView = UIImageView()
    private let messageLabel = UILabel()
    private let retryButton = UIButton(type: .system)
    private let stackView = UIStackView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(message: String) {
        messageLabel.text = message
    }
    private func setupUI() {
        iconImageView.image = UIImage(systemName: "exclamationmark.triangle")
        iconImageView.tintColor = .secondaryLabel
        iconImageView.contentMode = .scaleAspectFit

        messageLabel.font = AppTypography.body
        messageLabel.textColor = AppColors.primaryText
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0

        var config = UIButton.Configuration.filled()
        config.title = Localization.text("common.retry")
        config.baseBackgroundColor = AppColors.primaryText
        config.baseForegroundColor = AppColors.background
        config.cornerStyle = .large
        retryButton.configuration = config
        retryButton.addTarget(self, action: #selector(retryTapped), for: .touchUpInside)

        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.alignment = .center
        stackView.addArrangedSubview(iconImageView)
        stackView.addArrangedSubview(messageLabel)
        stackView.addArrangedSubview(retryButton)

        addSubview(stackView)
        stackView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            iconImageView.widthAnchor.constraint(equalToConstant: 44),
            iconImageView.heightAnchor.constraint(equalToConstant: 44),

            stackView.centerYAnchor.constraint(equalTo: centerYAnchor),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 32),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -32)
        ])
        }
    
    @objc private func retryTapped() {
           onRetry?()
       }
}
