//
//  LooadingFooterView.swift
//  SayfaArasi
//
//  Created by elif uyar on 1.12.2026.
//

import UIKit

final class LoadingFooterView: UICollectionReusableView{
    static let reuseIdentifier = "LoadingFooterView"
    
    private let activityIndicator = UIActivityIndicatorView(style: .medium)
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        activityIndicator.hidesWhenStopped = true
        addSubview(activityIndicator)
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setLoading(_ isLoading: Bool){
        if isLoading {
            activityIndicator.startAnimating()
        }else{
            activityIndicator.stopAnimating()
        }
    }
}
