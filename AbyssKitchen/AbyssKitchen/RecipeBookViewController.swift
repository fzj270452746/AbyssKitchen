import UIKit

class RecipeBookViewController: UIViewController {

    private let bgView = AbyssBackgroundView()
    private var tableView: UITableView!
    private var searchBar: UISearchBar!
    private var filteredRecipes: [Recipe] = GameDatabase.recipes
    private var rarityFilter: IngredientRarity? = nil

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
        let navBar = UIView()
        navBar.translatesAutoresizingMaskIntoConstraints = false

        let backBtn = UIButton(type: .system)
        backBtn.setTitle("← Back", for: .normal)
        backBtn.setTitleColor(AbyssTheme.Color.textSecond, for: .normal)
        backBtn.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        backBtn.translatesAutoresizingMaskIntoConstraints = false
        backBtn.addTarget(self, action: #selector(goBack), for: .touchUpInside)

        let titleLabel = UILabel()
        titleLabel.text = "📖  Recipe Book"
        titleLabel.font = .systemFont(ofSize: 18, weight: .heavy)
        titleLabel.textColor = AbyssTheme.Color.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.layer.shadowColor = AbyssTheme.Color.neonViolet.cgColor
        titleLabel.layer.shadowOffset = .zero
        titleLabel.layer.shadowRadius = 8
        titleLabel.layer.shadowOpacity = 0.6

        let countLabel = UILabel()
        countLabel.text = "\(GameDatabase.recipes.count) recipes"
        countLabel.font = .systemFont(ofSize: 12)
        countLabel.textColor = AbyssTheme.Color.textDim
        countLabel.textAlignment = .right
        countLabel.translatesAutoresizingMaskIntoConstraints = false

        navBar.addSubview(backBtn)
        navBar.addSubview(titleLabel)
        navBar.addSubview(countLabel)

        // Search bar
        searchBar = UISearchBar()
        searchBar.placeholder = "Search recipes or ingredients..."
        searchBar.barStyle = .black
        searchBar.searchBarStyle = .minimal
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        searchBar.delegate = self
        searchBar.tintColor = AbyssTheme.Color.neonViolet
        if let tf = searchBar.value(forKey: "searchField") as? UITextField {
            tf.textColor = AbyssTheme.Color.textPrimary
            tf.backgroundColor = UIColor(white: 0.1, alpha: 1)
            tf.layer.cornerRadius = 10
            tf.clipsToBounds = true
        }

        // Rarity filter chips
        let filterStack = UIStackView()
        filterStack.axis = .horizontal
        filterStack.spacing = 8
        filterStack.translatesAutoresizingMaskIntoConstraints = false

        let allChip = makeFilterChip(title: "All", tag: -1)
        let commonChip = makeFilterChip(title: "⬜ Common", tag: 0)
        let rareChip = makeFilterChip(title: "🔵 Rare", tag: 1)
        let legendChip = makeFilterChip(title: "🟡 Legend", tag: 2)
        [allChip, commonChip, rareChip, legendChip].forEach { filterStack.addArrangedSubview($0) }

        // Table
        tableView = UITableView()
        tableView.backgroundColor = .clear
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(RecipeCell.self, forCellReuseIdentifier: "RecipeCell")
        tableView.separatorColor = AbyssTheme.Color.separator
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.showsVerticalScrollIndicator = false
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 80

        [navBar, searchBar, filterStack, tableView].forEach { view.addSubview($0) }

        NSLayoutConstraint.activate([
            navBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            navBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            navBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            navBar.heightAnchor.constraint(equalToConstant: 44),

            backBtn.leadingAnchor.constraint(equalTo: navBar.leadingAnchor),
            backBtn.centerYAnchor.constraint(equalTo: navBar.centerYAnchor),
            titleLabel.centerXAnchor.constraint(equalTo: navBar.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: navBar.centerYAnchor),
            countLabel.trailingAnchor.constraint(equalTo: navBar.trailingAnchor),
            countLabel.centerYAnchor.constraint(equalTo: navBar.centerYAnchor),

            searchBar.topAnchor.constraint(equalTo: navBar.bottomAnchor, constant: 4),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 10),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -10),

            filterStack.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 6),
            filterStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),

            tableView.topAnchor.constraint(equalTo: filterStack.bottomAnchor, constant: 10),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
        ])
    }

    private func makeFilterChip(title: String, tag: Int) -> UIButton {
        let b = UIButton(type: .system)
        b.setTitle(title, for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 11, weight: .semibold)
        b.setTitleColor(AbyssTheme.Color.textSecond, for: .normal)
        b.backgroundColor = UIColor(white: 0.1, alpha: 1)
        b.layer.cornerRadius = 12
        b.layer.borderWidth = 1
        b.layer.borderColor = AbyssTheme.Color.separator.cgColor
        b.contentEdgeInsets = UIEdgeInsets(top: 5, left: 10, bottom: 5, right: 10)
        b.tag = tag
        b.addTarget(self, action: #selector(filterTapped(_:)), for: .touchUpInside)
        return b
    }

    @objc private func filterTapped(_ sender: UIButton) {
        switch sender.tag {
        case 0: rarityFilter = .common
        case 1: rarityFilter = .rare
        case 2: rarityFilter = .legend
        default: rarityFilter = nil
        }
        applyFilter()
    }

    private func applyFilter() {
        let query = searchBar.text?.lowercased() ?? ""
        filteredRecipes = GameDatabase.recipes.filter { recipe in
            let matchesQuery = query.isEmpty ||
                recipe.name.lowercased().contains(query) ||
                recipe.ingredientIDs.contains(where: { id in
                    GameDatabase.ingredients.first(where: { $0.id == id })?.name.lowercased().contains(query) ?? false
                })
            // Recipe has no rarity — skip rarity filter
            return matchesQuery
        }
        tableView.reloadData()
    }

    @objc private func goBack() {
        navigationController?.popViewController(animated: true)
    }
}

// MARK: - Search
extension RecipeBookViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange text: String) { applyFilter() }
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) { searchBar.resignFirstResponder() }
}

// MARK: - TableView
extension RecipeBookViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tv: UITableView, numberOfRowsInSection s: Int) -> Int { filteredRecipes.count }
    func tableView(_ tv: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        let cell = tv.dequeueReusableCell(withIdentifier: "RecipeCell", for: ip) as! RecipeCell
        cell.configure(with: filteredRecipes[ip.row])
        return cell
    }
    func tableView(_ tv: UITableView, didSelectRowAt ip: IndexPath) {
        tv.deselectRow(at: ip, animated: true)
    }
}

// MARK: - RecipeCell
class RecipeCell: UITableViewCell {
    private let emojiLabel = UILabel()
    private let nameLabel = UILabel()
    private let rarityBadge = UILabel()
    private let ingredientsLabel = UILabel()
    private let rewardLabel = UILabel()
    private var gradLayer: CAGradientLayer?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        selectionStyle = .none

        let bg = UIView()
        bg.translatesAutoresizingMaskIntoConstraints = false
        bg.layer.cornerRadius = AbyssTheme.Radius.small
        let grad = CAGradientLayer()
        grad.colors = [
            UIColor(red: 0.12, green: 0.07, blue: 0.22, alpha: 1).cgColor,
            UIColor(red: 0.07, green: 0.04, blue: 0.14, alpha: 1).cgColor
        ]
        grad.startPoint = CGPoint(x: 0, y: 0)
        grad.endPoint = CGPoint(x: 1, y: 1)
        grad.cornerRadius = AbyssTheme.Radius.small
        bg.layer.insertSublayer(grad, at: 0)
        gradLayer = grad
        contentView.addSubview(bg)

        emojiLabel.font = .systemFont(ofSize: 36)
        emojiLabel.translatesAutoresizingMaskIntoConstraints = false

        nameLabel.font = .systemFont(ofSize: 15, weight: .bold)
        nameLabel.textColor = AbyssTheme.Color.textPrimary
        nameLabel.translatesAutoresizingMaskIntoConstraints = false

        rarityBadge.font = .systemFont(ofSize: 10, weight: .bold)
        rarityBadge.layer.cornerRadius = 8
        rarityBadge.clipsToBounds = true
        rarityBadge.textAlignment = .center
        rarityBadge.translatesAutoresizingMaskIntoConstraints = false

        ingredientsLabel.font = .systemFont(ofSize: 11)
        ingredientsLabel.textColor = AbyssTheme.Color.textSecond
        ingredientsLabel.numberOfLines = 2
        ingredientsLabel.translatesAutoresizingMaskIntoConstraints = false

        rewardLabel.font = .systemFont(ofSize: 12, weight: .semibold)
        rewardLabel.textColor = AbyssTheme.Color.neonGold
        rewardLabel.textAlignment = .right
        rewardLabel.translatesAutoresizingMaskIntoConstraints = false

        [emojiLabel, nameLabel, rarityBadge, ingredientsLabel, rewardLabel].forEach { bg.addSubview($0) }

        NSLayoutConstraint.activate([
            bg.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 5),
            bg.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -5),
            bg.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            bg.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),

            emojiLabel.leadingAnchor.constraint(equalTo: bg.leadingAnchor, constant: 12),
            emojiLabel.centerYAnchor.constraint(equalTo: bg.centerYAnchor),

            nameLabel.leadingAnchor.constraint(equalTo: emojiLabel.trailingAnchor, constant: 10),
            nameLabel.topAnchor.constraint(equalTo: bg.topAnchor, constant: 12),

            rarityBadge.leadingAnchor.constraint(equalTo: nameLabel.trailingAnchor, constant: 6),
            rarityBadge.centerYAnchor.constraint(equalTo: nameLabel.centerYAnchor),
            rarityBadge.widthAnchor.constraint(greaterThanOrEqualToConstant: 50),
            rarityBadge.heightAnchor.constraint(equalToConstant: 18),

            ingredientsLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            ingredientsLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            ingredientsLabel.trailingAnchor.constraint(equalTo: rewardLabel.leadingAnchor, constant: -8),
            ingredientsLabel.bottomAnchor.constraint(equalTo: bg.bottomAnchor, constant: -12),

            rewardLabel.trailingAnchor.constraint(equalTo: bg.trailingAnchor, constant: -12),
            rewardLabel.centerYAnchor.constraint(equalTo: ingredientsLabel.centerYAnchor),
        ])
    }
    required init?(coder: NSCoder) { fatalError() }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradLayer?.frame = contentView.subviews.first?.bounds ?? .zero
    }

    func configure(with recipe: Recipe) {
        // Recipe has no emoji field — derive from first ingredient
        let firstIngEmoji = recipe.ingredientIDs.first.flatMap { GameDatabase.ingredient(by: $0) }?.emoji ?? "🍽"
        emojiLabel.text = firstIngEmoji
        nameLabel.text = recipe.name

        let ingNames = recipe.ingredientIDs.compactMap { id -> String? in
            if id == "ANY" { return "Any" }
            if id == "MEAT" { return "Any Meat" }
            return GameDatabase.ingredient(by: id).map { "\($0.emoji)\($0.name)" }
        }.joined(separator: "  +  ")
        ingredientsLabel.text = ingNames.isEmpty ? "Special" : ingNames

        let baseCoins = recipe.ingredientIDs.compactMap { GameDatabase.ingredient(by: $0)?.basePrice }.reduce(0, +)
        let earnedCoins = Int(Double(baseCoins) * recipe.priceMultiplier)
        rewardLabel.text = "💰 ~\(earnedCoins)  ·  Sat \(recipe.baseSatisfaction)%"

        // Derive rarity from price multiplier
        if recipe.priceMultiplier >= 2.5 {
            rarityBadge.text = " Legend "
            rarityBadge.textColor = AbyssTheme.Color.rarityLegend
            rarityBadge.backgroundColor = AbyssTheme.Color.rarityLegend.withAlphaComponent(0.15)
        } else if recipe.priceMultiplier >= 1.5 {
            rarityBadge.text = " Rare "
            rarityBadge.textColor = AbyssTheme.Color.rarityRare
            rarityBadge.backgroundColor = AbyssTheme.Color.rarityRare.withAlphaComponent(0.15)
        } else {
            rarityBadge.text = " Common "
            rarityBadge.textColor = AbyssTheme.Color.textSecond
            rarityBadge.backgroundColor = UIColor(white: 0.18, alpha: 1)
        }
    }
}
