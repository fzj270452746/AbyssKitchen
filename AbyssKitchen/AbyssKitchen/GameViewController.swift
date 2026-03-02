import UIKit

class GameViewController: UIViewController {

    private let gm = GameManager.shared
    private var slotView: SlotMachineView!
    private var ingredientCollectionView: UICollectionView!
    private var customerTableView: UITableView!
    private var startCookingButton: NeonButton!
    private var eventBanner: UIView!
    private var eventLabel: UILabel!
    private var headerLabel: UILabel!
    private var coinsBadge: UILabel!
    private let bgView = AbyssBackgroundView()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackground()
        setupUI()
        showEventBannerIfNeeded()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        ingredientCollectionView.reloadData()
    }

    // MARK: - Setup
    private func setupBackground() {
        bgView.frame = view.bounds
        bgView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(bgView)
    }

    private func setupUI() {
        // Nav bar area header
        let navBar = UIView()
        navBar.translatesAutoresizingMaskIntoConstraints = false

        let backBtn = UIButton(type: .system)
        backBtn.setTitle("← Back", for: .normal)
        backBtn.setTitleColor(AbyssTheme.Color.textSecond, for: .normal)
        backBtn.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        backBtn.translatesAutoresizingMaskIntoConstraints = false
        backBtn.addTarget(self, action: #selector(goBack), for: .touchUpInside)

        headerLabel = UILabel()
        headerLabel.font = .systemFont(ofSize: 18, weight: .heavy)
        headerLabel.textColor = AbyssTheme.Color.textPrimary
        headerLabel.textAlignment = .center
        headerLabel.translatesAutoresizingMaskIntoConstraints = false
        headerLabel.text = "Day \(gm.save.currentDay)"
        headerLabel.layer.shadowColor = AbyssTheme.Color.neonCrimson.cgColor
        headerLabel.layer.shadowOffset = .zero
        headerLabel.layer.shadowRadius = 8
        headerLabel.layer.shadowOpacity = 0.6

        coinsBadge = UILabel()
        coinsBadge.font = .systemFont(ofSize: 13, weight: .bold)
        coinsBadge.textColor = AbyssTheme.Color.neonGold
        coinsBadge.textAlignment = .right
        coinsBadge.translatesAutoresizingMaskIntoConstraints = false
        coinsBadge.text = "💰 \(gm.save.coins)"

        // Event banner
        eventBanner = UIView()
        eventBanner.translatesAutoresizingMaskIntoConstraints = false
        eventBanner.layer.cornerRadius = AbyssTheme.Radius.small
        eventBanner.layer.borderWidth = 1
        eventBanner.layer.borderColor = AbyssTheme.Color.neonGold.withAlphaComponent(0.6).cgColor
        eventBanner.layer.shadowColor = AbyssTheme.Color.neonGold.cgColor
        eventBanner.layer.shadowOffset = .zero
        eventBanner.layer.shadowRadius = 8
        eventBanner.layer.shadowOpacity = 0.5
        eventBanner.backgroundColor = UIColor(red: 0.18, green: 0.12, blue: 0.02, alpha: 1)
        eventBanner.isHidden = true

        eventLabel = UILabel()
        eventLabel.font = .systemFont(ofSize: 12, weight: .semibold)
        eventLabel.textColor = AbyssTheme.Color.neonGold
        eventLabel.textAlignment = .center
        eventLabel.translatesAutoresizingMaskIntoConstraints = false
        eventBanner.addSubview(eventLabel)

        // Slot view
        slotView = SlotMachineView()
        slotView.translatesAutoresizingMaskIntoConstraints = false
        slotView.onSpinComplete = { [weak self] _ in
            self?.ingredientCollectionView.reloadData()
            self?.coinsBadge.text = "💰 \(self?.gm.save.coins ?? 0)"
        }

        // Ingredients section
        let ingHeader = makeSection(title: "TODAY'S INGREDIENTS", accent: AbyssTheme.Color.neonOrange)

        let rarityLegend = UILabel()
        rarityLegend.text = "⬜ Common  🔵 Rare  🟡 Legendary"
        rarityLegend.font = .systemFont(ofSize: 10, weight: .medium)
        rarityLegend.textColor = AbyssTheme.Color.textDim
        rarityLegend.translatesAutoresizingMaskIntoConstraints = false

        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = CGSize(width: 68, height: 76)
        layout.minimumInteritemSpacing = 10
        layout.sectionInset = UIEdgeInsets(top: 0, left: 4, bottom: 0, right: 4)
        ingredientCollectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        ingredientCollectionView.backgroundColor = .clear
        ingredientCollectionView.dataSource = self
        ingredientCollectionView.delegate = self
        ingredientCollectionView.register(IngredientCell.self, forCellWithReuseIdentifier: "IngredientCell")
        ingredientCollectionView.translatesAutoresizingMaskIntoConstraints = false
        ingredientCollectionView.showsHorizontalScrollIndicator = false

        // Customers section
        let custHeader = makeSection(title: "TODAY'S GUESTS", accent: AbyssTheme.Color.neonCyan)

        customerTableView = UITableView()
        customerTableView.backgroundColor = .clear
        customerTableView.dataSource = self
        customerTableView.delegate = self
        customerTableView.register(CustomerCell.self, forCellReuseIdentifier: "CustomerCell")
        customerTableView.separatorColor = AbyssTheme.Color.separator
        customerTableView.translatesAutoresizingMaskIntoConstraints = false
        customerTableView.showsVerticalScrollIndicator = false

        // Cook button
        startCookingButton = NeonButton(
            title: "🍳   ASSIGN & COOK",
            gradient: AbyssTheme.Gradient.lava,
            glow: AbyssTheme.Color.neonOrange,
            height: 56
        )
        startCookingButton.addTarget(self, action: #selector(startCooking), for: .touchUpInside)
        startCookingButton.startPulseAnimation(scale: 1.03, duration: 2.0)

        [navBar, eventBanner, slotView, ingHeader, rarityLegend,
         ingredientCollectionView, custHeader, customerTableView, startCookingButton].forEach {
            view.addSubview($0)
        }
        navBar.addSubview(backBtn)
        navBar.addSubview(headerLabel)
        navBar.addSubview(coinsBadge)

        NSLayoutConstraint.activate([
            navBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            navBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            navBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            navBar.heightAnchor.constraint(equalToConstant: 44),

            backBtn.leadingAnchor.constraint(equalTo: navBar.leadingAnchor),
            backBtn.centerYAnchor.constraint(equalTo: navBar.centerYAnchor),

            headerLabel.centerXAnchor.constraint(equalTo: navBar.centerXAnchor),
            headerLabel.centerYAnchor.constraint(equalTo: navBar.centerYAnchor),

            coinsBadge.trailingAnchor.constraint(equalTo: navBar.trailingAnchor),
            coinsBadge.centerYAnchor.constraint(equalTo: navBar.centerYAnchor),

            eventBanner.topAnchor.constraint(equalTo: navBar.bottomAnchor, constant: 6),
            eventBanner.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            eventBanner.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            eventBanner.heightAnchor.constraint(equalToConstant: 32),
            eventLabel.centerXAnchor.constraint(equalTo: eventBanner.centerXAnchor),
            eventLabel.centerYAnchor.constraint(equalTo: eventBanner.centerYAnchor),
            eventLabel.leadingAnchor.constraint(equalTo: eventBanner.leadingAnchor, constant: 8),
            eventLabel.trailingAnchor.constraint(equalTo: eventBanner.trailingAnchor, constant: -8),

            slotView.topAnchor.constraint(equalTo: eventBanner.bottomAnchor, constant: 10),
            slotView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            slotView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),

            ingHeader.topAnchor.constraint(equalTo: slotView.bottomAnchor, constant: 14),
            ingHeader.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),

            rarityLegend.topAnchor.constraint(equalTo: ingHeader.bottomAnchor, constant: 4),
            rarityLegend.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),

            ingredientCollectionView.topAnchor.constraint(equalTo: rarityLegend.bottomAnchor, constant: 8),
            ingredientCollectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            ingredientCollectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            ingredientCollectionView.heightAnchor.constraint(equalToConstant: 84),

            custHeader.topAnchor.constraint(equalTo: ingredientCollectionView.bottomAnchor, constant: 14),
            custHeader.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),

            customerTableView.topAnchor.constraint(equalTo: custHeader.bottomAnchor, constant: 8),
            customerTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            customerTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            customerTableView.bottomAnchor.constraint(equalTo: startCookingButton.topAnchor, constant: -12),

            startCookingButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            startCookingButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            startCookingButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
        ])
    }

    private func makeSection(title: String, accent: UIColor) -> UILabel {
        let l = UILabel()
        l.font = .systemFont(ofSize: 10, weight: .heavy)
        l.textColor = accent
        l.translatesAutoresizingMaskIntoConstraints = false
        let attr = NSAttributedString(string: title, attributes: [.kern: 2.0])
        l.attributedText = attr
        l.layer.shadowColor = accent.cgColor
        l.layer.shadowOffset = .zero
        l.layer.shadowRadius = 6
        l.layer.shadowOpacity = 0.7
        return l
    }

    private func showEventBannerIfNeeded() {
        if let event = gm.activeEvent {
            eventBanner.isHidden = false
            eventLabel.text = "⚡ \(event.title): \(event.desc)"
        }
    }

    @objc private func startCooking() {
        guard !gm.dailyIngredients.isEmpty else {
            showAlert("Spin the slot machine first to get ingredients!")
            return
        }
        let vc = AssignViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func goBack() {
        navigationController?.popViewController(animated: true)
    }

    private func showAlert(_ msg: String) {
        let alert = UIAlertController(title: nil, message: msg, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - CollectionView
extension GameViewController: UICollectionViewDataSource, UICollectionViewDelegate {

    private var groupedIngredients: [(Ingredient, Int)] {
        var counts: [(Ingredient, Int)] = []
        for ing in gm.dailyIngredients {
            if let idx = counts.firstIndex(where: { $0.0.id == ing.id }) {
                counts[idx].1 += 1
            } else {
                counts.append((ing, 1))
            }
        }
        return counts
    }

    func collectionView(_ cv: UICollectionView, numberOfItemsInSection s: Int) -> Int {
        groupedIngredients.count
    }
    func collectionView(_ cv: UICollectionView, cellForItemAt ip: IndexPath) -> UICollectionViewCell {
        let cell = cv.dequeueReusableCell(withReuseIdentifier: "IngredientCell", for: ip) as! IngredientCell
        let (ing, count) = groupedIngredients[ip.item]
        cell.configure(with: ing, count: count)
        return cell
    }
    func collectionView(_ cv: UICollectionView, shouldSelectItemAt ip: IndexPath) -> Bool { false }
}

// MARK: - TableView
extension GameViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tv: UITableView, numberOfRowsInSection s: Int) -> Int { gm.todayCustomers.count }
    func tableView(_ tv: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        let cell = tv.dequeueReusableCell(withIdentifier: "CustomerCell", for: ip) as! CustomerCell
        cell.configure(with: gm.todayCustomers[ip.row])
        return cell
    }
    func tableView(_ tv: UITableView, heightForRowAt ip: IndexPath) -> CGFloat { 68 }
}

// MARK: - IngredientCell
class IngredientCell: UICollectionViewCell {
    private let emojiLabel = UILabel()
    private let nameLabel = UILabel()
    private let countLabel = UILabel()
    private var gradLayer: CAGradientLayer?

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.layer.cornerRadius = AbyssTheme.Radius.small
        contentView.clipsToBounds = false

        let grad = CAGradientLayer()
        grad.colors = [
            UIColor(red: 0.14, green: 0.09, blue: 0.24, alpha: 1).cgColor,
            UIColor(red: 0.08, green: 0.05, blue: 0.14, alpha: 1).cgColor
        ]
        grad.startPoint = CGPoint(x: 0, y: 0)
        grad.endPoint = CGPoint(x: 1, y: 1)
        grad.cornerRadius = AbyssTheme.Radius.small
        contentView.layer.insertSublayer(grad, at: 0)
        gradLayer = grad

        emojiLabel.font = .systemFont(ofSize: 30)
        emojiLabel.textAlignment = .center
        nameLabel.font = .systemFont(ofSize: 9, weight: .medium)
        nameLabel.textColor = AbyssTheme.Color.textSecond
        nameLabel.textAlignment = .center
        nameLabel.adjustsFontSizeToFitWidth = true
        countLabel.font = .systemFont(ofSize: 10, weight: .bold)
        countLabel.textColor = AbyssTheme.Color.neonGold
        countLabel.textAlignment = .center

        let stack = UIStackView(arrangedSubviews: [emojiLabel, nameLabel, countLabel])
        stack.axis = .vertical
        stack.spacing = 1
        stack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            stack.widthAnchor.constraint(equalTo: contentView.widthAnchor, constant: -4),
        ])
    }
    required init?(coder: NSCoder) { fatalError() }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradLayer?.frame = contentView.bounds
    }

    override var isHighlighted: Bool { didSet { } }
    override var isSelected: Bool { didSet { } }

    func configure(with ingredient: Ingredient, count: Int, selected: Bool = false) {
        emojiLabel.text = ingredient.emoji
        nameLabel.text = ingredient.name
        countLabel.text = count > 1 ? "×\(count)" : ""

        if selected {
            contentView.layer.borderWidth = 2
            contentView.layer.borderColor = AbyssTheme.Color.neonGreen.cgColor
            contentView.layer.shadowColor = AbyssTheme.Color.neonGreen.cgColor
            contentView.layer.shadowOffset = .zero
            contentView.layer.shadowRadius = 8
            contentView.layer.shadowOpacity = 0.8
            gradLayer?.colors = [
                UIColor(red: 0.08, green: 0.28, blue: 0.14, alpha: 1).cgColor,
                UIColor(red: 0.04, green: 0.16, blue: 0.10, alpha: 1).cgColor
            ]
        } else {
            contentView.layer.shadowOpacity = 0
            gradLayer?.colors = [
                UIColor(red: 0.14, green: 0.09, blue: 0.24, alpha: 1).cgColor,
                UIColor(red: 0.08, green: 0.05, blue: 0.14, alpha: 1).cgColor
            ]
            switch ingredient.rarity {
            case .common:
                contentView.layer.borderWidth = 0
            case .rare:
                contentView.layer.borderWidth = 1.5
                contentView.layer.borderColor = AbyssTheme.Color.rarityRare.cgColor
                contentView.layer.shadowColor = AbyssTheme.Color.rarityRare.cgColor
                contentView.layer.shadowOffset = .zero
                contentView.layer.shadowRadius = 6
                contentView.layer.shadowOpacity = 0.5
            case .legend:
                contentView.layer.borderWidth = 2
                contentView.layer.borderColor = AbyssTheme.Color.rarityLegend.cgColor
                contentView.layer.shadowColor = AbyssTheme.Color.rarityLegend.cgColor
                contentView.layer.shadowOffset = .zero
                contentView.layer.shadowRadius = 8
                contentView.layer.shadowOpacity = 0.7
            }
        }
    }
}

// MARK: - CustomerCell
class CustomerCell: UITableViewCell {
    private let emojiLabel = UILabel()
    private let nameLabel = UILabel()
    private let infoLabel = UILabel()
    private let tipBadge = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        selectionStyle = .none

        emojiLabel.font = .systemFont(ofSize: 34)
        emojiLabel.translatesAutoresizingMaskIntoConstraints = false

        nameLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        nameLabel.textColor = AbyssTheme.Color.textPrimary
        nameLabel.translatesAutoresizingMaskIntoConstraints = false

        infoLabel.font = .systemFont(ofSize: 11)
        infoLabel.textColor = AbyssTheme.Color.textSecond
        infoLabel.translatesAutoresizingMaskIntoConstraints = false

        tipBadge.font = .systemFont(ofSize: 11, weight: .bold)
        tipBadge.textColor = AbyssTheme.Color.neonGold
        tipBadge.textAlignment = .right
        tipBadge.translatesAutoresizingMaskIntoConstraints = false

        // Subtle separator line at bottom
        let sep = UIView()
        sep.backgroundColor = AbyssTheme.Color.separator
        sep.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(sep)

        [emojiLabel, nameLabel, infoLabel, tipBadge].forEach { contentView.addSubview($0) }

        NSLayoutConstraint.activate([
            emojiLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            emojiLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),

            nameLabel.leadingAnchor.constraint(equalTo: emojiLabel.trailingAnchor, constant: 12),
            nameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 14),

            infoLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            infoLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 3),

            tipBadge.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            tipBadge.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),

            sep.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            sep.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            sep.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            sep.heightAnchor.constraint(equalToConstant: 0.5),
        ])
    }
    required init?(coder: NSCoder) { fatalError() }

    func configure(with customer: Customer) {
        emojiLabel.text = customer.emoji
        nameLabel.text = customer.name

        let prefs = customer.preferredTags.tagNames.joined(separator: " · ")
        if prefs.isEmpty {
            infoLabel.text = "Rep +\(customer.reputationReward)"
        } else {
            infoLabel.text = "♥ \(prefs)  ·  Rep +\(customer.reputationReward)"
        }

        tipBadge.text = "💰 \(customer.tipMin)~\(customer.tipMax)"
    }
}
