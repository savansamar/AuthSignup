//
//  DropdownTableView.swift
//  SignUp
//
//  Created by savan soni on 22/03/26.
//

//
//  DropdownTableView.swift
//  SignUp
//
//  Created by savan soni on 22/03/26.
//

import UIKit

class DropdownTableView: UIView {

    // MARK: - Properties
    private var dropdownWindow: UIWindow?
    private let headerView = UIView()
    private let titleLabel = UILabel()
    private let arrowImageView = UIImageView()

    var items: [String] = [] {
        didSet { selectedItem = items.first }
    }

    var selectedItem: String? {
        didSet { titleLabel.text = selectedItem ?? "" }
    }

    var onSelect: ((String) -> Void)?
    private let rowHeight: CGFloat = 44
    private let cornerRadius: CGFloat = 20

    // MARK: - Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        layer.borderWidth = 0
        layer.borderColor = UIColor.clear.cgColor
        layer.shadowOpacity = 0
        clipsToBounds = false
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.borderWidth = 0
        layer.borderColor = UIColor.clear.cgColor
    }

    // MARK: - Setup
    private func setupViews() {
        backgroundColor = .clear
        clipsToBounds = false

        headerView.backgroundColor = .orange
        headerView.layer.cornerRadius = cornerRadius
        headerView.layer.cornerCurve = .continuous
        headerView.layer.borderWidth = 0
        headerView.layer.borderColor = UIColor.clear.cgColor
        headerView.clipsToBounds = true
        headerView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(headerView)

        // ✅ Title label with auto shrink
        titleLabel.font = UIFont(name: "Avenir Next", size: 16)?.withTraits(traits: .traitBold)
        titleLabel.textColor = .black
        titleLabel.numberOfLines = 1
        titleLabel.adjustsFontSizeToFitWidth = true       // ✅ Auto shrink
        titleLabel.minimumScaleFactor = 0.6               // ✅ Shrinks down to 60% of font size
        titleLabel.lineBreakMode = .byClipping
        titleLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(titleLabel)

        // ✅ Arrow — fixed size, never shrinks
        arrowImageView.image = UIImage(systemName: "chevron.down")
        arrowImageView.tintColor = .black
        arrowImageView.contentMode = .scaleAspectFit
        arrowImageView.setContentHuggingPriority(.required, for: .horizontal)
        arrowImageView.setContentCompressionResistancePriority(.required, for: .horizontal)
        arrowImageView.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(arrowImageView)

        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: topAnchor),
            headerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            headerView.bottomAnchor.constraint(equalTo: bottomAnchor),

            // Arrow fixed 20x20 on right
            arrowImageView.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -16),
            arrowImageView.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            arrowImageView.widthAnchor.constraint(equalToConstant: 20),
            arrowImageView.heightAnchor.constraint(equalToConstant: 20),

            // Title fills remaining space
            titleLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: arrowImageView.leadingAnchor, constant: -8),
            titleLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            titleLabel.heightAnchor.constraint(equalTo: headerView.heightAnchor)
        ])

        let tap = UITapGestureRecognizer(target: self, action: #selector(toggleDropdown))
        headerView.isUserInteractionEnabled = true
        headerView.addGestureRecognizer(tap)
    }

    @objc private func toggleDropdown() {
        if dropdownWindow != nil {
            dismissDropdown()
        } else {
            showDropdown()
        }
    }

    private func showDropdown() {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene else { return }

        let frameOnScreen = self.convert(self.bounds, to: nil)

        let window = UIWindow(windowScene: scene)
        window.windowLevel = .alert + 1
        window.backgroundColor = .clear

        let vc = DropdownPopupVC()
        vc.items = items.filter { $0 != selectedItem }
        vc.anchorFrame = frameOnScreen
        vc.rowHeight = rowHeight
        vc.cornerRadius = cornerRadius
        vc.selectedTitle = selectedItem ?? ""

        vc.onSelect = { [weak self] selected in
            guard let self = self else { return }
            self.selectedItem = selected
            self.onSelect?(selected)
            self.dismissDropdown()
        }
        vc.onDismiss = { [weak self] in
            self?.dismissDropdown()
        }

        window.rootViewController = vc
        window.makeKeyAndVisible()
        self.dropdownWindow = window

        UIView.animate(withDuration: 0.2) {
            self.arrowImageView.transform = CGAffineTransform(rotationAngle: .pi)
        }
    }

    private func dismissDropdown() {
        dropdownWindow?.isHidden = true
        dropdownWindow = nil
        UIView.animate(withDuration: 0.2) {
            self.arrowImageView.transform = .identity
        }
    }
}


// MARK: - DropdownPopupVC
class DropdownPopupVC: UIViewController {

    var items: [String] = []
    var anchorFrame: CGRect = .zero
    var rowHeight: CGFloat = 44
    var cornerRadius: CGFloat = 20
    var selectedTitle: String = ""
    var onSelect: ((String) -> Void)?
    var onDismiss: (() -> Void)?

    private let wrapperView = UIView()
    private let tableView = UITableView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear

        let tap = UITapGestureRecognizer(target: self, action: #selector(handleOutsideTap))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)

        setupWrapper()
    }

    private func setupWrapper() {
        let headerHeight = anchorFrame.height
        let tableHeight  = CGFloat(items.count) * rowHeight
        let totalHeight  = headerHeight + tableHeight

        // WrapperView
        wrapperView.backgroundColor = .orange
        wrapperView.clipsToBounds = true
        wrapperView.layer.cornerRadius = cornerRadius
        wrapperView.layer.cornerCurve = .continuous
        wrapperView.layer.borderWidth = 0
        wrapperView.layer.borderColor = UIColor.clear.cgColor
        wrapperView.frame = CGRect(
            x: anchorFrame.minX,
            y: anchorFrame.minY,
            width: anchorFrame.width,
            height: headerHeight
        )
        view.addSubview(wrapperView)

        // Header
        let header = UIView(frame: CGRect(
            x: 0, y: 0,
            width: anchorFrame.width,
            height: headerHeight
        ))
        header.backgroundColor = .orange
        header.layer.borderWidth = 0
        header.layer.borderColor = UIColor.clear.cgColor
        wrapperView.addSubview(header)

        // Arrow in header
        let arrowPadding: CGFloat = 16
        let arrowSize: CGFloat = 20
        let arrowX = anchorFrame.width - arrowSize - arrowPadding
        let arrowY = (headerHeight - arrowSize) / 2

        let arrowImageView = UIImageView(frame: CGRect(
            x: arrowX, y: arrowY,
            width: arrowSize, height: arrowSize
        ))
        arrowImageView.image = UIImage(systemName: "chevron.up")
        arrowImageView.tintColor = .black
        arrowImageView.contentMode = .scaleAspectFit
        header.addSubview(arrowImageView)

        // ✅ Title in header — auto shrink enabled
        let labelX: CGFloat = 16
        let labelWidth = arrowX - labelX - 8

        let titleLabel = UILabel(frame: CGRect(
            x: labelX,
            y: 0,
            width: labelWidth,
            height: headerHeight
        ))
        titleLabel.text = selectedTitle
        titleLabel.font = UIFont(name: "Avenir Next", size: 16)?.withTraits(traits: .traitBold)
        titleLabel.textColor = .black
        titleLabel.numberOfLines = 1
        titleLabel.adjustsFontSizeToFitWidth = true    // ✅ Auto shrink
        titleLabel.minimumScaleFactor = 0.6            // ✅ Min 60%
        titleLabel.lineBreakMode = .byClipping
        header.addSubview(titleLabel)

        // TableView
        tableView.frame = CGRect(
            x: 0,
            y: headerHeight,
            width: anchorFrame.width,
            height: tableHeight
        )
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(DropdownCell.self, forCellReuseIdentifier: "DropdownCell")
        tableView.rowHeight = rowHeight
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
        tableView.layer.borderWidth = 0
        tableView.layer.borderColor = UIColor.clear.cgColor
        tableView.layer.shadowOpacity = 0
        tableView.tableHeaderView = UIView(frame: CGRect(x: 0, y: 0, width: 0, height: CGFloat.leastNormalMagnitude))
        tableView.tableFooterView = UIView(frame: CGRect(x: 0, y: 0, width: 0, height: CGFloat.leastNormalMagnitude))
        tableView.contentInset = .zero
        tableView.isScrollEnabled = false
        if #available(iOS 15.0, *) {
            tableView.sectionHeaderTopPadding = 0
        }
        wrapperView.addSubview(tableView)

        // Header tap to dismiss
        let headerTap = UITapGestureRecognizer(target: self, action: #selector(headerTapped))
        header.isUserInteractionEnabled = true
        header.addGestureRecognizer(headerTap)

        // Animate open
        UIView.animate(withDuration: 0.25, delay: 0, options: .curveEaseOut) {
            self.wrapperView.frame.size.height = totalHeight
        }
    }

    @objc private func headerTapped() {
        UIView.animate(withDuration: 0.2, delay: 0, options: .curveEaseIn) {
            self.wrapperView.frame.size.height = self.anchorFrame.height
        } completion: { _ in
            self.onDismiss?()
        }
    }

    @objc private func handleOutsideTap(_ gesture: UITapGestureRecognizer) {
        let location = gesture.location(in: view)
        if !wrapperView.frame.contains(location) {
            onDismiss?()
        }
    }
}

// MARK: - TableView
extension DropdownPopupVC: UITableViewDelegate, UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: "DropdownCell", for: indexPath) as! DropdownCell
        cell.configure(title: items[indexPath.row], isLast: indexPath.row == items.count - 1)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        onSelect?(items[indexPath.row])
    }
}


// MARK: - DropdownCell
class DropdownCell: UITableViewCell {

    private let label = UILabel()
    private let separatorLine = UIView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        backgroundView = nil
        selectedBackgroundView = UIView()
        selectedBackgroundView?.backgroundColor = .clear
        selectionStyle = .none
        layer.borderWidth = 0
        layer.borderColor = UIColor.clear.cgColor

        // ✅ Auto shrink on cell label too
        label.font = UIFont(name: "Avenir Next", size: 16)?.withTraits(traits: .traitBold)
        label.textColor = .black
        label.numberOfLines = 1
        label.adjustsFontSizeToFitWidth = true        // ✅ Auto shrink
        label.minimumScaleFactor = 0.6                // ✅ Min 60%
        label.lineBreakMode = .byClipping
        label.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(label)

        separatorLine.backgroundColor = UIColor.black.withAlphaComponent(0.15)
        separatorLine.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(separatorLine)

        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            label.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            label.heightAnchor.constraint(equalTo: contentView.heightAnchor),  // ✅ Full height for shrink to work

            separatorLine.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            separatorLine.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            separatorLine.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            separatorLine.heightAnchor.constraint(equalToConstant: 0.5)
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(title: String, isLast: Bool = false) {
        label.text = title
        separatorLine.isHidden = isLast
    }
}
