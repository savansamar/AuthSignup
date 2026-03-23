//
//  UITextField.swift
//  SignUp
//
//  Created by savan soni on 20/03/26.
//

import Foundation
import UIKit

extension UITextField {

    func applyPlaceholderStyle() {
        guard let text = self.placeholder else { return }

        let baseFont = UIFont(name: "Avenir Next", size: 16)
            ?? UIFont.systemFont(ofSize: 16)

        let boldFont = baseFont.withTraits(traits: .traitBold)

        self.attributedPlaceholder = NSAttributedString(
            string: text,
            attributes: [
                .font: boldFont,
                .foregroundColor: UIColor.black
            ]
        )
    }
}
