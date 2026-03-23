//
//  InputTextView.swift
//  SignUp
//
//  Created by savan soni on 20/03/26.
//

import UIKit

class InputTextView: UIView {

    // MARK: - Outlets
    @IBOutlet private weak var containerView: UIView!
    @IBOutlet weak var textField: UITextField!
    @IBOutlet private weak var rightImageView: UIImageView!

    var placeholder: String? {
        didSet {
            textField.placeholder = placeholder
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        loadNib()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        loadNib()
    }

    private func loadNib() {
        guard let view = Bundle.main.loadNibNamed("InputTextView", owner: self, options: nil)?.first as? UIView else {
            print("❌ XIB not loaded")
            return
        }

        view.frame = bounds
        view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(view)

        setupUI()
    }

    // MARK: - Setup

    private func setupUI() {
        containerView.layer.cornerRadius = 7
        containerView.layer.borderWidth = 1
        containerView.layer.borderColor = UIColor.lightGray.cgColor

        textField.font = UIFont(name: "Avenir Next", size: 16)
            ?? UIFont.systemFont(ofSize: 14)
        rightImageView.contentMode = .scaleAspectFit
        rightImageView.isHidden = true
        textField.applyPlaceholderStyle()
    }

    func configure(
        placeholder: String,
        image: UIImage?
    ) {
        textField.placeholder = placeholder
        rightImageView.image = image
        textField.applyPlaceholderStyle()
    }
}
