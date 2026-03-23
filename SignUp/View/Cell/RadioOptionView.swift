//
//  RadioOptionView.swift
//  SignUp
//
//  Created by savan soni on 20/03/26.
//

import UIKit

class RadioOptionView: UIView {

    // MARK: - Outlets
    @IBOutlet private weak var containerView: UIView!
    @IBOutlet private weak var iconImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!

    var onTap: (() -> Void)?

    var isSelectedOption: Bool = false {
        didSet {
            updateUI()
        }
    }

    // MARK: - Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        loadNib()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        loadNib()
    }

    private func loadNib() {
        let view = Bundle.main.loadNibNamed("RadioOptionView", owner: self, options: nil)?.first as! UIView
        
        view.frame = bounds
        view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        
        addSubview(view)

        setupUI()
        setupGesture()
    }

    // MARK: - Setup

    private func setupUI() {
        containerView.layer.cornerRadius = 10
        containerView.layer.borderWidth = 1
        updateUI()
    }

    private func setupGesture() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        addGestureRecognizer(tap)
    }

    @objc private func handleTap() {
        onTap?()
    }

    private func updateUI() {
        if isSelectedOption {
            iconImageView.image = UIImage(systemName: "largecircle.fill.circle")
            iconImageView.tintColor = .systemGreen
            containerView.layer.borderColor = UIColor.systemGreen.cgColor
            containerView.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.1)
            titleLabel.textColor = UIColor(named: "ActiveText")

        } else {
            iconImageView.image = UIImage(systemName: "circle")
            iconImageView.tintColor = .lightGray
            containerView.layer.borderColor = UIColor.lightGray.cgColor
            containerView.backgroundColor = .clear
            titleLabel.textColor = UIColor(named: "TextPlaceholder")
        }
    }

    // MARK: - Public

    func configure(title: String, isSelected: Bool) {
        titleLabel.text = title
        self.isSelectedOption = isSelected
    }
}
