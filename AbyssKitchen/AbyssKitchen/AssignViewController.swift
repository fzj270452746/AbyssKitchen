import UIKit

class AssignViewController: UIViewController {

    private let gm = GameManager.shared
    private var assignments: [String: [Ingredient]] = [:]  // customerId -> ingredients
    private var selectedCustomerIndex: Int = 0
    private var selectedIngredients: [Ingredient] = []

    private let bgView = AbyssBackgroundView()
    private var customerCollectionView: UICollectionView!
    private var ingredientCollectionView: UICollectionView!
    private var recipeHintCard: AbyssCard!
    private var customerPrefLabel: UILabel!
    private var recipeHintLabel: UILabel!
    private var confirmButton: NeonButton!
    private var assignedBadge: UILabel!

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackground()
        setupUI()
    }

    // MARK: - Setup
    private func setupBackground() {
        bgView.frame = view.bounds
        bgView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(bgView)
    }

    private func setupUI() {
        // Nav
        let navBar = UIView()
        navBar.translatesAutoresizingMaskIntoConstraints = false

        let backBtn = UIButton(type: .system)
        backBtn.setTitle("← Back", for: .normal)
        backBtn.setTitleColor(AbyssTheme.Color.textSecond, for: .normal)
        backBtn.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        backBtn.translatesAutoresizingMaskIntoConstraints = false
        backBtn.addTarget(self, action: #selector(goBack), for: .touchUpInside)

        let titleLabel = UILabel()
        titleLabel.text = "Assign Dishes"
        titleLabel.font = .systemFont(ofSize: 18, weight: .heavy)
        titleLabel.textColor = AbyssTheme.Color.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.layer.shadowColor = AbyssTheme.Color.neonOrange.cgColor
        titleLabel.layer.shadowOffset = .zero
        titleLabel.layer.shadowRadius = 8
        titleLabel.layer.shadowOpacity = 0.6

        assignedBadge = UILabel()
        assignedBadge.font = .systemFont(ofSize: 12, weight: .bold)
        assignedBadge.textColor = AbyssTheme.Color.neonGreen
        assignedBadge.textAlignment = .right
        assignedBadge.translatesAutoresizingMaskIntoConstraints = false
        updateAssignedBadge()

        navBar.addSubview(backBtn)
        navBar.addSubview(titleLabel)
        navBar.addSubview(assignedBadge)

        // Customer section header
        let custHeader = makeSectionLabel("GUESTS", color: AbyssTheme.Color.neonCyan)

        // Customer collection
        let custLayout = UICollectionViewFlowLayout()
        custLayout.scrollDirection = .horizontal
        custLayout.itemSize = CGSize(width: 72, height: 88)
        custLayout.minimumInteritemSpacing = 10
        custLayout.sectionInset = UIEdgeInsets(top: 0, left: 4, bottom: 0, right: 4)
        customerCollectionView = UICollectionView(frame: .zero, collectionViewLayout: custLayout)
        customerCollectionView.backgroundColor = .clear
        customerCollectionView.dataSource = self
        customerCollectionView.delegate = self
        customerCollectionView.register(AssignCustomerCell.self, forCellWithReuseIdentifier: "AssignCustomerCell")
        customerCollectionView.translatesAutoresizingMaskIntoConstraints = false
        customerCollectionView.showsHorizontalScrollIndicator = false

        // Recipe hint card
        recipeHintCard = AbyssCard(cornerRadius: AbyssTheme.Radius.medium)
        recipeHintCard.layer.borderColor = AbyssTheme.Color.neonOrange.withAlphaComponent(0.4).cgColor

        customerPrefLabel = UILabel()
        customerPrefLabel.font = .systemFont(ofSize: 11, weight: .semibold)
        customerPrefLabel.textColor = AbyssTheme.Color.neonCyan
        customerPrefLabel.numberOfLines = 0
        customerPrefLabel.textAlignment = .center
        customerPrefLabel.translatesAutoresizingMaskIntoConstraints = false
        recipeHintCard.addSubview(customerPrefLabel)

        recipeHintLabel = UILabel()
        recipeHintLabel.font = .systemFont(ofSize: 12, weight: .medium)
        recipeHintLabel.textColor = AbyssTheme.Color.textSecond
        recipeHintLabel.numberOfLines = 0
        recipeHintLabel.textAlignment = .center
        recipeHintLabel.translatesAutoresizingMaskIntoConstraints = false
        recipeHintCard.addSubview(recipeHintLabel)

        // Ingredient section header
        let ingHeader = makeSectionLabel("INGREDIENTS  (tap to assign)", color: AbyssTheme.Color.neonOrange)

        // Ingredient collection
        let ingLayout = UICollectionViewFlowLayout()
        ingLayout.scrollDirection = .vertical
        ingLayout.minimumInteritemSpacing = 10
        ingLayout.minimumLineSpacing = 10
        ingLayout.sectionInset = UIEdgeInsets(top: 4, left: 4, bottom: 4, right: 4)
        ingredientCollectionView = UICollectionView(frame: .zero, collectionViewLayout: ingLayout)
        ingredientCollectionView.backgroundColor = .clear
        ingredientCollectionView.dataSource = self
        ingredientCollectionView.delegate = self
        ingredientCollectionView.register(AssignIngredientCell.self, forCellWithReuseIdentifier: "AssignIngredientCell")
        ingredientCollectionView.translatesAutoresizingMaskIntoConstraints = false
        ingredientCollectionView.allowsMultipleSelection = true

        // Confirm button
        confirmButton = NeonButton(
            title: "✅   CONFIRM ALL",
            gradient: AbyssTheme.Gradient.lava,
            glow: AbyssTheme.Color.neonOrange,
            height: 56
        )
        confirmButton.addTarget(self, action: #selector(confirmAssignments), for: .touchUpInside)

        [navBar, custHeader, customerCollectionView,
         recipeHintCard, ingHeader, ingredientCollectionView, confirmButton].forEach {
            view.addSubview($0)
        }

        NSLayoutConstraint.activate([
            navBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            navBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            navBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            navBar.heightAnchor.constraint(equalToConstant: 44),

            backBtn.leadingAnchor.constraint(equalTo: navBar.leadingAnchor),
            backBtn.centerYAnchor.constraint(equalTo: navBar.centerYAnchor),
            titleLabel.centerXAnchor.constraint(equalTo: navBar.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: navBar.centerYAnchor),
            assignedBadge.trailingAnchor.constraint(equalTo: navBar.trailingAnchor),
            assignedBadge.centerYAnchor.constraint(equalTo: navBar.centerYAnchor),

            custHeader.topAnchor.constraint(equalTo: navBar.bottomAnchor, constant: 14),
            custHeader.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),

            customerCollectionView.topAnchor.constraint(equalTo: custHeader.bottomAnchor, constant: 8),
            customerCollectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            customerCollectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            customerCollectionView.heightAnchor.constraint(equalToConstant: 96),

            recipeHintCard.topAnchor.constraint(equalTo: customerCollectionView.bottomAnchor, constant: 10),
            recipeHintCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            recipeHintCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            customerPrefLabel.topAnchor.constraint(equalTo: recipeHintCard.topAnchor, constant: 10),
            customerPrefLabel.leadingAnchor.constraint(equalTo: recipeHintCard.leadingAnchor, constant: 12),
            customerPrefLabel.trailingAnchor.constraint(equalTo: recipeHintCard.trailingAnchor, constant: -12),
            recipeHintLabel.topAnchor.constraint(equalTo: customerPrefLabel.bottomAnchor, constant: 4),
            recipeHintLabel.bottomAnchor.constraint(equalTo: recipeHintCard.bottomAnchor, constant: -10),
            recipeHintLabel.leadingAnchor.constraint(equalTo: recipeHintCard.leadingAnchor, constant: 12),
            recipeHintLabel.trailingAnchor.constraint(equalTo: recipeHintCard.trailingAnchor, constant: -12),

            ingHeader.topAnchor.constraint(equalTo: recipeHintCard.bottomAnchor, constant: 14),
            ingHeader.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),

            ingredientCollectionView.topAnchor.constraint(equalTo: ingHeader.bottomAnchor, constant: 8),
            ingredientCollectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            ingredientCollectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            ingredientCollectionView.bottomAnchor.constraint(equalTo: confirmButton.topAnchor, constant: -12),

            confirmButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            confirmButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            confirmButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
        ])

        updateRecipeHint()
    }

    private func makeSectionLabel(_ text: String, color: UIColor) -> UILabel {
        let l = UILabel()
        l.font = .systemFont(ofSize: 10, weight: .heavy)
        l.textColor = color
        l.translatesAutoresizingMaskIntoConstraints = false
        l.attributedText = NSAttributedString(string: text, attributes: [.kern: 2.0])
        l.layer.shadowColor = color.cgColor
        l.layer.shadowOffset = .zero
        l.layer.shadowRadius = 5
        l.layer.shadowOpacity = 0.6
        return l
    }

    private func updateRecipeHint() {
        guard selectedCustomerIndex < gm.todayCustomers.count else { return }
        let customer = gm.todayCustomers[selectedCustomerIndex]
        let assigned = assignments[customer.id] ?? []
        let assignedIds = assigned.map { $0.id }

        // --- 顾客偏好行 ---
        let prefs = customer.preferredTags.tagNames.joined(separator: " · ")
        var prefText = prefs.isEmpty ? "No preference" : "♥ Likes: \(prefs)"
        if let mechanic = customer.specialMechanic {
            switch mechanic {
            case .dragonRequired:
                prefText += "  ⚠️ Must include Dragon Heart or walks out!"
            case .phoenixBonus:
                prefText += "  ✨ Bonus rare ingredient at ≥90% satisfaction"
            case .expertBonus:
                prefText += "  🍳 Magic dishes give +10% satisfaction"
            }
        }
        customerPrefLabel.text = prefText

        // --- 菜谱匹配行 ---
        // Find matching recipes
        let matches = GameDatabase.recipes.filter { recipe in
            recipe.ingredientIDs.filter { $0 != "ANY" && $0 != "MEAT" }.allSatisfy { assignedIds.contains($0) }
        }

        if assigned.isEmpty {
            recipeHintLabel.text = "Select ingredients for \(customer.name)"
            recipeHintLabel.textColor = AbyssTheme.Color.textDim
        } else if matches.isEmpty {
            recipeHintLabel.text = "No matching recipe yet — keep adding ingredients"
            recipeHintLabel.textColor = AbyssTheme.Color.neonOrange.withAlphaComponent(0.8)
        } else {
            let names = matches.map { $0.name }.joined(separator: "  ·  ")
            recipeHintLabel.text = "✨ Match: \(names)"
            recipeHintLabel.textColor = AbyssTheme.Color.neonGreen
        }
    }

    private func updateAssignedBadge() {
        let total = gm.todayCustomers.count
        let done = assignments.filter { !$0.value.isEmpty }.count
        assignedBadge.text = "\(done)/\(total) assigned"
    }

    // MARK: - Actions
    @objc private func confirmAssignments() {
        // Write assignments into GameManager and proceed
        gm.assignments = assignments
        let vc = SettlementViewController()
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func goBack() {
        navigationController?.popViewController(animated: true)
    }
}

// MARK: - CollectionView DataSource / Delegate
extension AssignViewController: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {

    func collectionView(_ cv: UICollectionView, numberOfItemsInSection s: Int) -> Int {
        if cv == customerCollectionView { return gm.todayCustomers.count }
        return gm.dailyIngredients.count
    }

    func collectionView(_ cv: UICollectionView, cellForItemAt ip: IndexPath) -> UICollectionViewCell {
        if cv == customerCollectionView {
            let cell = cv.dequeueReusableCell(withReuseIdentifier: "AssignCustomerCell", for: ip) as! AssignCustomerCell
            let customer = gm.todayCustomers[ip.item]
            let assigned = assignments[customer.id] ?? []
            cell.configure(with: customer, assignedCount: assigned.count, selected: ip.item == selectedCustomerIndex)
            return cell
        } else {
            let cell = cv.dequeueReusableCell(withReuseIdentifier: "AssignIngredientCell", for: ip) as! AssignIngredientCell
            let ing = gm.dailyIngredients[ip.item]
            let isSelected = assignments[selectedCustomerIndex < gm.todayCustomers.count ? gm.todayCustomers[selectedCustomerIndex].id : ""]?.contains(where: { $0.id == ing.id }) ?? false
            cell.configure(with: ing, selected: isSelected)
            return cell
        }
    }

    func collectionView(_ cv: UICollectionView, didSelectItemAt ip: IndexPath) {
        if cv == customerCollectionView {
            selectedCustomerIndex = ip.item
            customerCollectionView.reloadData()
            ingredientCollectionView.reloadData()
            updateRecipeHint()
        } else {
            guard selectedCustomerIndex < gm.todayCustomers.count else { return }
            let customer = gm.todayCustomers[selectedCustomerIndex]
            let ing = gm.dailyIngredients[ip.item]
            var list = assignments[customer.id] ?? []
            if let idx = list.firstIndex(where: { $0.id == ing.id }) {
                list.remove(at: idx)
            } else {
                list.append(ing)
            }
            assignments[customer.id] = list
            ingredientCollectionView.reloadItems(at: [ip])
            customerCollectionView.reloadData()
            updateRecipeHint()
            updateAssignedBadge()
        }
    }

    func collectionView(_ cv: UICollectionView, layout: UICollectionViewLayout, sizeForItemAt ip: IndexPath) -> CGSize {
        if cv == ingredientCollectionView {
            let w = (cv.bounds.width - 44) / 4
            return CGSize(width: w, height: w + 12)
        }
        return CGSize(width: 72, height: 88)
    }
}

// MARK: - AssignCustomerCell
class AssignCustomerCell: UICollectionViewCell {
    private let emojiLabel = UILabel()
    private let nameLabel = UILabel()
    private let countLabel = UILabel()
    private var gradLayer: CAGradientLayer?

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.layer.cornerRadius = AbyssTheme.Radius.small
        contentView.clipsToBounds = false

        let grad = CAGradientLayer()
        grad.cornerRadius = AbyssTheme.Radius.small
        contentView.layer.insertSublayer(grad, at: 0)
        gradLayer = grad

        emojiLabel.font = .systemFont(ofSize: 32)
        emojiLabel.textAlignment = .center
        nameLabel.font = .systemFont(ofSize: 9, weight: .medium)
        nameLabel.textColor = AbyssTheme.Color.textSecond
        nameLabel.textAlignment = .center
        nameLabel.adjustsFontSizeToFitWidth = true
        countLabel.font = .systemFont(ofSize: 10, weight: .bold)
        countLabel.textAlignment = .center

        let stack = UIStackView(arrangedSubviews: [emojiLabel, nameLabel, countLabel])
        stack.axis = .vertical
        stack.spacing = 2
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

    func configure(with customer: Customer, assignedCount: Int, selected: Bool) {
        emojiLabel.text = customer.emoji
        nameLabel.text = customer.name
        countLabel.text = assignedCount > 0 ? "🍽 ×\(assignedCount)" : ""
        countLabel.textColor = assignedCount > 0 ? AbyssTheme.Color.neonGreen : .clear

        if selected {
            gradLayer?.colors = [
                UIColor(red: 0.20, green: 0.08, blue: 0.35, alpha: 1).cgColor,
                UIColor(red: 0.12, green: 0.05, blue: 0.22, alpha: 1).cgColor
            ]
            contentView.layer.borderWidth = 2
            contentView.layer.borderColor = AbyssTheme.Color.neonCyan.cgColor
            contentView.layer.shadowColor = AbyssTheme.Color.neonCyan.cgColor
            contentView.layer.shadowOffset = .zero
            contentView.layer.shadowRadius = 8
            contentView.layer.shadowOpacity = 0.7
        } else {
            gradLayer?.colors = [
                UIColor(red: 0.10, green: 0.06, blue: 0.18, alpha: 1).cgColor,
                UIColor(red: 0.06, green: 0.03, blue: 0.12, alpha: 1).cgColor
            ]
            contentView.layer.borderWidth = assignedCount > 0 ? 1 : 0
            contentView.layer.borderColor = AbyssTheme.Color.neonGreen.withAlphaComponent(0.5).cgColor
            contentView.layer.shadowOpacity = 0
        }
    }
}

// MARK: - AssignIngredientCell
class AssignIngredientCell: UICollectionViewCell {
    private let emojiLabel = UILabel()
    private let nameLabel = UILabel()
    private var gradLayer: CAGradientLayer?

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.layer.cornerRadius = AbyssTheme.Radius.small
        contentView.clipsToBounds = false

        let grad = CAGradientLayer()
        grad.cornerRadius = AbyssTheme.Radius.small
        contentView.layer.insertSublayer(grad, at: 0)
        gradLayer = grad

        emojiLabel.font = .systemFont(ofSize: 28)
        emojiLabel.textAlignment = .center
        nameLabel.font = .systemFont(ofSize: 9, weight: .medium)
        nameLabel.textColor = AbyssTheme.Color.textSecond
        nameLabel.textAlignment = .center
        nameLabel.adjustsFontSizeToFitWidth = true

        let stack = UIStackView(arrangedSubviews: [emojiLabel, nameLabel])
        stack.axis = .vertical
        stack.spacing = 2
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

    func configure(with ingredient: Ingredient, selected: Bool) {
        emojiLabel.text = ingredient.emoji
        nameLabel.text = ingredient.name

        if selected {
            gradLayer?.colors = [
                UIColor(red: 0.08, green: 0.28, blue: 0.14, alpha: 1).cgColor,
                UIColor(red: 0.04, green: 0.16, blue: 0.10, alpha: 1).cgColor
            ]
            contentView.layer.borderWidth = 2
            contentView.layer.borderColor = AbyssTheme.Color.neonGreen.cgColor
            contentView.layer.shadowColor = AbyssTheme.Color.neonGreen.cgColor
            contentView.layer.shadowOffset = .zero
            contentView.layer.shadowRadius = 8
            contentView.layer.shadowOpacity = 0.8
        } else {
            gradLayer?.colors = [
                UIColor(red: 0.12, green: 0.07, blue: 0.20, alpha: 1).cgColor,
                UIColor(red: 0.07, green: 0.04, blue: 0.13, alpha: 1).cgColor
            ]
            contentView.layer.borderWidth = 0
            contentView.layer.shadowOpacity = 0
        }
    }
}

// MARK: - Safe subscript
private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
