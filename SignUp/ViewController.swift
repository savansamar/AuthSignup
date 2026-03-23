//
//  ViewController.swift
//  SignUp
//
//  Created by savan soni on 19/03/26.
//

import UIKit

class ViewController: UIViewController {
    
    @IBOutlet weak var dropdownHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var languageDropdown: DropdownTableView!
    //    @IBOutlet weak var languageButton: UIButton!
    @IBOutlet weak var signupDescriptionView: UITextView!
    @IBOutlet weak var inputFieldStackView: UIStackView!
    @IBOutlet weak var collegeOption: RadioOptionView!
    @IBOutlet weak var mosuqueOption: RadioOptionView!
    @IBOutlet weak var mosqueName: InputTextView!
    @IBOutlet weak var mosqueAddress: InputTextView!
    @IBOutlet weak var firstName: InputTextView!
    @IBOutlet weak var lastName: InputTextView!
    @IBOutlet weak var email: InputTextView!
    @IBOutlet weak var password: InputTextView!
    @IBOutlet weak var confirmPassword: InputTextView!
    @IBOutlet weak var mobilePassword: InputTextView!
    @IBOutlet weak var registerButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setup()
        binding()
        
        let placeholders = [
            "Name of Mosque",
            "Mosque Address",
            "First Name",
            "Last Name",
            "Email ID",
            "Password",
            "Confirm Password",
            "Mobile Password"
        ]

        for (index, view) in inputFieldStackView.arrangedSubviews.enumerated() {
            if let inputView = view as? InputTextView {
                inputView.placeholder = placeholders[index]
            }
        }
    }
    
    func setup(){
//        languageButton.applyLanguageStyle(
//            title: "Eng",
//            icon: "chevron.down"
//        )
        
        languageDropdown.layer.borderWidth = 1
        languageDropdown.layer.cornerRadius = 8
        languageDropdown.clipsToBounds = true
      
        languageDropdown.items = ["Eng", "Hin", "Spa"]
        languageDropdown.onSelect = {  (selected: String) in
                   print("Selected: \(selected)")
               }
        
        registerButton.applyLanguageStyle(
            title: "Register",
            backgroundColor: UIColor(named: "button")!,
            textColor: .white
        )
        
        setupSignupDescriptionView()
        mosuqueOption.configure(title: "Mosque", isSelected: false)
        collegeOption.configure(title: "College/University", isSelected: false)
    }
    
    func binding() {
        mosuqueOption.onTap = { [weak self] in
               self?.selectOption(self?.mosuqueOption)
        }

        collegeOption.onTap = { [weak self] in
               self?.selectOption(self?.collegeOption)
        }
    }
    
    func selectOption(_ selected: RadioOptionView?) {
        mosuqueOption.isSelectedOption = false
           collegeOption.isSelectedOption = false
           selected?.isSelectedOption = true
    }
    
    private func setupSignupDescriptionView() {
        signupDescriptionView.delegate = self
        signupDescriptionView.applySignupDescription(
            fullText: "I already have an account. Login",
            highlightedText: "Login",
            link: "action://login"
        )
    }
    
    @IBAction func onPressRegister(_ sender: Any) {
     print("onPressRegister")
    }
}

// MARK: - UITextViewDelegate

extension ViewController: UITextViewDelegate {
    func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange) -> Bool {
        if URL.absoluteString == "action://login" {
            print("Login tapped")
            return false
        }
        return true
    }
}
