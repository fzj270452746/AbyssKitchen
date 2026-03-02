import UIKit

class SettingsViewController: UIViewController {

    private let gm = GameManager.shared
    private let bgView = AbyssBackgroundView()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackground()
        setupUI()
    }

    private func setupBackground() {
        bgView.frame = view.bounds
        bgView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(bgView)
    }

    private func setupUI() {
        // Nav
        let backBtn = UIButton(type: .system)
        backBtn.setTitle("← Back", for: .normal)
        backBtn.setTitleColor(AbyssTheme.Color.textSecond, for: .normal)
        backBtn.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        backBtn.translatesAutoresizingMaskIntoConstraints = false
        backBtn.addTarget(self, action: #selector(goBack), for: .touchUpInside)

        let titleLabel = UILabel()
        titleLabel.text = "⚙️  Settings"
        titleLabel.font = .systemFont(ofSize: 18, weight: .heavy)
        titleLabel.textColor = AbyssTheme.Color.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.layer.shadowColor = AbyssTheme.Color.neonCyan.cgColor
        titleLabel.layer.shadowOffset = .zero
        titleLabel.layer.shadowRadius = 8
        titleLabel.layer.shadowOpacity = 0.5

        // Info card
        let infoCard = AbyssCard(cornerRadius: AbyssTheme.Radius.large)
        infoCard.layer.borderColor = AbyssTheme.Color.neonCyan.withAlphaComponent(0.25).cgColor

        let infoTitle = UILabel()
        infoTitle.text = "GAME INFO"
        infoTitle.font = .systemFont(ofSize: 10, weight: .heavy)
        infoTitle.textColor = AbyssTheme.Color.neonCyan
        infoTitle.translatesAutoresizingMaskIntoConstraints = false
        infoTitle.attributedText = NSAttributedString(string: "GAME INFO", attributes: [.kern: 2.0])

        let langRow  = makeInfoRow(icon: "🌐", label: "Language", value: "English")
        let verRow   = makeInfoRow(icon: "📱", label: "Version",  value: "v1.0")
        let dayRow   = makeInfoRow(icon: "📅", label: "Current Day", value: "Day \(gm.save.currentDay)")
        let levelRow = makeInfoRow(icon: "⭐", label: "Restaurant Level", value: "Lv.\(gm.save.restaurantLevel)")
        let coinRow  = makeInfoRow(icon: "💰", label: "Coins", value: "\(gm.save.coins)")

        let rowStack = UIStackView(arrangedSubviews: [langRow, verRow, dayRow, levelRow, coinRow])
        rowStack.axis = .vertical
        rowStack.spacing = 0
        rowStack.translatesAutoresizingMaskIntoConstraints = false

        // Dividers between rows
        for i in 0..<(rowStack.arrangedSubviews.count - 1) {
            let div = UIView()
            div.backgroundColor = AbyssTheme.Color.separator
            div.translatesAutoresizingMaskIntoConstraints = false
            div.heightAnchor.constraint(equalToConstant: 1).isActive = true
            rowStack.insertArrangedSubview(div, at: i * 2 + 1)
        }

        [infoTitle, rowStack].forEach { infoCard.addSubview($0) }

        // Danger zone card
        let dangerCard = AbyssCard(cornerRadius: AbyssTheme.Radius.large)
        dangerCard.layer.borderColor = AbyssTheme.Color.neonCrimson.withAlphaComponent(0.35).cgColor
        dangerCard.layer.shadowColor = AbyssTheme.Color.neonCrimson.cgColor
        dangerCard.layer.shadowOpacity = 0.2

        let dangerTitle = UILabel()
        dangerTitle.text = "DANGER ZONE"
        dangerTitle.font = .systemFont(ofSize: 10, weight: .heavy)
        dangerTitle.textColor = AbyssTheme.Color.neonCrimson
        dangerTitle.translatesAutoresizingMaskIntoConstraints = false
        dangerTitle.attributedText = NSAttributedString(string: "DANGER ZONE", attributes: [.kern: 2.0])

        let dangerDesc = UILabel()
        dangerDesc.text = "This will permanently erase all progress, coins, recipes, and reputation. The abyss forgets nothing — but you can start fresh."
        dangerDesc.font = .systemFont(ofSize: 12)
        dangerDesc.textColor = AbyssTheme.Color.textSecond
        dangerDesc.numberOfLines = 0
        dangerDesc.textAlignment = .center
        dangerDesc.translatesAutoresizingMaskIntoConstraints = false

        let resetButton = UIButton(type: .system)
        resetButton.setTitle("🗑️   Reset All Progress", for: .normal)
        resetButton.setTitleColor(AbyssTheme.Color.neonCrimson, for: .normal)
        resetButton.titleLabel?.font = .systemFont(ofSize: 15, weight: .bold)
        resetButton.backgroundColor = UIColor(red: 0.18, green: 0.05, blue: 0.05, alpha: 1)
        resetButton.layer.cornerRadius = AbyssTheme.Radius.medium
        resetButton.layer.borderWidth = 1
        resetButton.layer.borderColor = AbyssTheme.Color.neonCrimson.withAlphaComponent(0.5).cgColor
        resetButton.layer.shadowColor = AbyssTheme.Color.neonCrimson.cgColor
        resetButton.layer.shadowOffset = .zero
        resetButton.layer.shadowRadius = 8
        resetButton.layer.shadowOpacity = 0.4
        resetButton.translatesAutoresizingMaskIntoConstraints = false
        resetButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
        resetButton.addTarget(self, action: #selector(confirmReset), for: .touchUpInside)

        [dangerTitle, dangerDesc, resetButton].forEach { dangerCard.addSubview($0) }

        // Credits
        let creditsLabel = UILabel()
        creditsLabel.text = "Abyss Kitchen  ·  v1.0  ·  Made with 🔥"
        creditsLabel.font = .systemFont(ofSize: 11)
        creditsLabel.textColor = AbyssTheme.Color.textDim
        creditsLabel.textAlignment = .center
        creditsLabel.translatesAutoresizingMaskIntoConstraints = false

        [backBtn, titleLabel, infoCard, dangerCard, creditsLabel].forEach { view.addSubview($0) }

        NSLayoutConstraint.activate([
            backBtn.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            backBtn.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),

            titleLabel.centerYAnchor.constraint(equalTo: backBtn.centerYAnchor),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            infoCard.topAnchor.constraint(equalTo: backBtn.bottomAnchor, constant: 24),
            infoCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            infoCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            infoTitle.topAnchor.constraint(equalTo: infoCard.topAnchor, constant: 16),
            infoTitle.leadingAnchor.constraint(equalTo: infoCard.leadingAnchor, constant: 16),

            rowStack.topAnchor.constraint(equalTo: infoTitle.bottomAnchor, constant: 12),
            rowStack.leadingAnchor.constraint(equalTo: infoCard.leadingAnchor),
            rowStack.trailingAnchor.constraint(equalTo: infoCard.trailingAnchor),
            rowStack.bottomAnchor.constraint(equalTo: infoCard.bottomAnchor, constant: -8),

            dangerCard.topAnchor.constraint(equalTo: infoCard.bottomAnchor, constant: 20),
            dangerCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            dangerCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            dangerTitle.topAnchor.constraint(equalTo: dangerCard.topAnchor, constant: 16),
            dangerTitle.leadingAnchor.constraint(equalTo: dangerCard.leadingAnchor, constant: 16),

            dangerDesc.topAnchor.constraint(equalTo: dangerTitle.bottomAnchor, constant: 10),
            dangerDesc.leadingAnchor.constraint(equalTo: dangerCard.leadingAnchor, constant: 16),
            dangerDesc.trailingAnchor.constraint(equalTo: dangerCard.trailingAnchor, constant: -16),

            resetButton.topAnchor.constraint(equalTo: dangerDesc.bottomAnchor, constant: 16),
            resetButton.leadingAnchor.constraint(equalTo: dangerCard.leadingAnchor, constant: 16),
            resetButton.trailingAnchor.constraint(equalTo: dangerCard.trailingAnchor, constant: -16),
            resetButton.bottomAnchor.constraint(equalTo: dangerCard.bottomAnchor, constant: -16),

            creditsLabel.topAnchor.constraint(equalTo: dangerCard.bottomAnchor, constant: 20),
            creditsLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        ])
    }

    private func makeInfoRow(icon: String, label: String, value: String) -> UIView {
        let row = UIView()
        row.translatesAutoresizingMaskIntoConstraints = false
        row.heightAnchor.constraint(equalToConstant: 50).isActive = true
        row.backgroundColor = .clear

        let iconLabel = UILabel()
        iconLabel.text = icon
        iconLabel.font = .systemFont(ofSize: 18)
        iconLabel.translatesAutoresizingMaskIntoConstraints = false

        let nameLabel = UILabel()
        nameLabel.text = label
        nameLabel.font = .systemFont(ofSize: 14, weight: .medium)
        nameLabel.textColor = AbyssTheme.Color.textPrimary
        nameLabel.translatesAutoresizingMaskIntoConstraints = false

        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        valueLabel.textColor = AbyssTheme.Color.textSecond
        valueLabel.textAlignment = .right
        valueLabel.translatesAutoresizingMaskIntoConstraints = false

        [iconLabel, nameLabel, valueLabel].forEach { row.addSubview($0) }

        NSLayoutConstraint.activate([
            iconLabel.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 16),
            iconLabel.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            nameLabel.leadingAnchor.constraint(equalTo: iconLabel.trailingAnchor, constant: 10),
            nameLabel.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            valueLabel.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -16),
            valueLabel.centerYAnchor.constraint(equalTo: row.centerYAnchor),
        ])
        return row
    }

    @objc private func confirmReset() {
        let alert = UIAlertController(
            title: "⚠️ Reset All Progress",
            message: "Are you sure? All coins, recipes, reputation, and progress will be permanently lost.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Reset", style: .destructive) { [weak self] _ in
            self?.gm.resetSave()
            self?.navigationController?.popToRootViewController(animated: true)
        })
        present(alert, animated: true)
    }

    @objc private func goBack() {
        navigationController?.popViewController(animated: true)
    }
}
