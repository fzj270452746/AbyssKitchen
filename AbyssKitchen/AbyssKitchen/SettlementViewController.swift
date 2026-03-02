import UIKit

class SettlementViewController: UIViewController {

    private let gm = GameManager.shared
    private var dayResult: GameManager.DayResult!
    private var results: [GameManager.CustomerResult] = []
    private let bgView = AbyssBackgroundView()
    private var tableView: UITableView!
    private var summaryCard: AbyssCard!
    private var coinsLabel: UILabel!
    private var repLabel: UILabel!
    private var levelUpBanner: UIView!
    private var continueButton: NeonButton!

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        dayResult = gm.settle()
        results = dayResult.customerResults
        setupBackground()
        setupUI()
        animateEntrance()
    }

    // MARK: - Setup
    private func setupBackground() {
        bgView.frame = view.bounds
        bgView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(bgView)
    }

    private func setupUI() {
        // Nav
        let titleLabel = UILabel()
        titleLabel.text = "Day \(gm.save.currentDay - 1) Results"
        titleLabel.font = .systemFont(ofSize: 20, weight: .heavy)
        titleLabel.textColor = AbyssTheme.Color.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.layer.shadowColor = AbyssTheme.Color.neonGold.cgColor
        titleLabel.layer.shadowOffset = .zero
        titleLabel.layer.shadowRadius = 10
        titleLabel.layer.shadowOpacity = 0.7

        // Summary card
        summaryCard = AbyssCard(cornerRadius: AbyssTheme.Radius.large)
        summaryCard.layer.borderColor = AbyssTheme.Color.neonGold.withAlphaComponent(0.4).cgColor

        let summaryTitle = UILabel()
        summaryTitle.text = "TODAY'S EARNINGS"
        summaryTitle.font = .systemFont(ofSize: 10, weight: .heavy)
        summaryTitle.textColor = AbyssTheme.Color.neonGold
        summaryTitle.translatesAutoresizingMaskIntoConstraints = false
        summaryTitle.attributedText = NSAttributedString(string: "TODAY'S EARNINGS", attributes: [.kern: 2.0])

        coinsLabel = UILabel()
        coinsLabel.font = .systemFont(ofSize: 36, weight: .heavy)
        coinsLabel.textColor = AbyssTheme.Color.neonGold
        coinsLabel.textAlignment = .center
        coinsLabel.translatesAutoresizingMaskIntoConstraints = false
        coinsLabel.layer.shadowColor = AbyssTheme.Color.neonGold.cgColor
        coinsLabel.layer.shadowOffset = .zero
        coinsLabel.layer.shadowRadius = 12
        coinsLabel.layer.shadowOpacity = 0.8

        repLabel = UILabel()
        repLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        repLabel.textColor = AbyssTheme.Color.neonViolet
        repLabel.textAlignment = .center
        repLabel.translatesAutoresizingMaskIntoConstraints = false

        let divider = UIView()
        divider.backgroundColor = AbyssTheme.Color.separator
        divider.translatesAutoresizingMaskIntoConstraints = false

        [summaryTitle, coinsLabel, divider, repLabel].forEach { summaryCard.addSubview($0) }

        // Level up banner
        levelUpBanner = UIView()
        levelUpBanner.translatesAutoresizingMaskIntoConstraints = false
        levelUpBanner.layer.cornerRadius = AbyssTheme.Radius.small
        levelUpBanner.layer.borderWidth = 1.5
        levelUpBanner.layer.borderColor = AbyssTheme.Color.neonGold.cgColor
        levelUpBanner.layer.shadowColor = AbyssTheme.Color.neonGold.cgColor
        levelUpBanner.layer.shadowOffset = .zero
        levelUpBanner.layer.shadowRadius = 12
        levelUpBanner.layer.shadowOpacity = 0.8
        levelUpBanner.backgroundColor = UIColor(red: 0.22, green: 0.15, blue: 0.03, alpha: 1)
        levelUpBanner.isHidden = true

        let levelUpLabel = UILabel()
        levelUpLabel.text = "🎉  LEVEL UP!  Restaurant upgraded!"
        levelUpLabel.font = .systemFont(ofSize: 13, weight: .heavy)
        levelUpLabel.textColor = AbyssTheme.Color.neonGold
        levelUpLabel.textAlignment = .center
        levelUpLabel.translatesAutoresizingMaskIntoConstraints = false
        levelUpBanner.addSubview(levelUpLabel)

        // Results section header
        let resultsHeader = makeSectionLabel("GUEST RESULTS", color: AbyssTheme.Color.neonCyan)

        // Table
        tableView = UITableView()
        tableView.backgroundColor = .clear
        tableView.dataSource = self
        tableView.register(SettlementCell.self, forCellReuseIdentifier: "SettlementCell")
        tableView.separatorColor = AbyssTheme.Color.separator
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.showsVerticalScrollIndicator = false

        // Continue button
        continueButton = NeonButton(
            title: "🌙   NEXT DAY",
            gradient: AbyssTheme.Gradient.hellfire,
            glow: AbyssTheme.Color.neonCrimson,
            height: 56
        )
        continueButton.addTarget(self, action: #selector(nextDay), for: .touchUpInside)

        [titleLabel, summaryCard, levelUpBanner, resultsHeader, tableView, continueButton].forEach {
            view.addSubview($0)
        }

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            summaryCard.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            summaryCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            summaryCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            summaryTitle.topAnchor.constraint(equalTo: summaryCard.topAnchor, constant: 16),
            summaryTitle.centerXAnchor.constraint(equalTo: summaryCard.centerXAnchor),

            coinsLabel.topAnchor.constraint(equalTo: summaryTitle.bottomAnchor, constant: 8),
            coinsLabel.centerXAnchor.constraint(equalTo: summaryCard.centerXAnchor),

            divider.topAnchor.constraint(equalTo: coinsLabel.bottomAnchor, constant: 12),
            divider.leadingAnchor.constraint(equalTo: summaryCard.leadingAnchor, constant: 20),
            divider.trailingAnchor.constraint(equalTo: summaryCard.trailingAnchor, constant: -20),
            divider.heightAnchor.constraint(equalToConstant: 0.5),

            repLabel.topAnchor.constraint(equalTo: divider.bottomAnchor, constant: 10),
            repLabel.centerXAnchor.constraint(equalTo: summaryCard.centerXAnchor),
            repLabel.bottomAnchor.constraint(equalTo: summaryCard.bottomAnchor, constant: -16),

            levelUpBanner.topAnchor.constraint(equalTo: summaryCard.bottomAnchor, constant: 10),
            levelUpBanner.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            levelUpBanner.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            levelUpBanner.heightAnchor.constraint(equalToConstant: 40),
            levelUpLabel.centerXAnchor.constraint(equalTo: levelUpBanner.centerXAnchor),
            levelUpLabel.centerYAnchor.constraint(equalTo: levelUpBanner.centerYAnchor),

            resultsHeader.topAnchor.constraint(equalTo: levelUpBanner.bottomAnchor, constant: 14),
            resultsHeader.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),

            tableView.topAnchor.constraint(equalTo: resultsHeader.bottomAnchor, constant: 8),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: continueButton.topAnchor, constant: -12),

            continueButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            continueButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            continueButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
        ])

        populateSummary()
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

    private func populateSummary() {
        coinsLabel.text = "+\(dayResult.totalCoins) 💰"
        let rep = dayResult.reputationChange
        repLabel.text = "Reputation \(rep >= 0 ? "+" : "")\(rep)  ·  Total: \(gm.save.reputation)"

        if dayResult.levelUp {
            levelUpBanner.isHidden = false
            levelUpBanner.startPulseAnimation(scale: 1.04, duration: 1.0)
        }
    }

    private func animateEntrance() {
        summaryCard.alpha = 0
        summaryCard.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        UIView.animate(withDuration: 0.6, delay: 0.15, usingSpringWithDamping: 0.75, initialSpringVelocity: 0.4) {
            self.summaryCard.alpha = 1
            self.summaryCard.transform = .identity
        }
        // Stagger table cells
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.tableView.reloadData()
        }
    }

    @objc private func nextDay() {
        // Pop back to home
        navigationController?.popToRootViewController(animated: true)
    }
}

// MARK: - TableView
extension SettlementViewController: UITableViewDataSource {
    func tableView(_ tv: UITableView, numberOfRowsInSection s: Int) -> Int { results.count }
    func tableView(_ tv: UITableView, cellForRowAt ip: IndexPath) -> UITableViewCell {
        let cell = tv.dequeueReusableCell(withIdentifier: "SettlementCell", for: ip) as! SettlementCell
        cell.configure(with: results[ip.row])
        return cell
    }
}

// MARK: - SettlementCell
class SettlementCell: UITableViewCell {
    private let emojiLabel = UILabel()
    private let nameLabel = UILabel()
    private let dishLabel = UILabel()
    private let coinsLabel = UILabel()
    private let repLabel = UILabel()
    private let satisfactionBar = UIView()
    private var satisfactionFill = UIView()
    private var fillWidth: NSLayoutConstraint!

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        selectionStyle = .none

        emojiLabel.font = .systemFont(ofSize: 30)
        emojiLabel.translatesAutoresizingMaskIntoConstraints = false

        nameLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        nameLabel.textColor = AbyssTheme.Color.textPrimary
        nameLabel.translatesAutoresizingMaskIntoConstraints = false

        dishLabel.font = .systemFont(ofSize: 11)
        dishLabel.textColor = AbyssTheme.Color.textSecond
        dishLabel.translatesAutoresizingMaskIntoConstraints = false

        coinsLabel.font = .systemFont(ofSize: 13, weight: .bold)
        coinsLabel.textColor = AbyssTheme.Color.neonGold
        coinsLabel.textAlignment = .right
        coinsLabel.translatesAutoresizingMaskIntoConstraints = false

        repLabel.font = .systemFont(ofSize: 10)
        repLabel.textColor = AbyssTheme.Color.neonViolet
        repLabel.textAlignment = .right
        repLabel.translatesAutoresizingMaskIntoConstraints = false

        satisfactionBar.backgroundColor = UIColor(white: 0.12, alpha: 1)
        satisfactionBar.layer.cornerRadius = 3
        satisfactionBar.translatesAutoresizingMaskIntoConstraints = false

        satisfactionFill.layer.cornerRadius = 3
        satisfactionFill.translatesAutoresizingMaskIntoConstraints = false
        satisfactionBar.addSubview(satisfactionFill)

        let sep = UIView()
        sep.backgroundColor = AbyssTheme.Color.separator
        sep.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(sep)

        [emojiLabel, nameLabel, dishLabel, coinsLabel, repLabel, satisfactionBar].forEach {
            contentView.addSubview($0)
        }

        fillWidth = satisfactionFill.widthAnchor.constraint(equalToConstant: 0)

        NSLayoutConstraint.activate([
            emojiLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            emojiLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),

            nameLabel.leadingAnchor.constraint(equalTo: emojiLabel.trailingAnchor, constant: 10),
            nameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),

            dishLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            dishLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 2),

            satisfactionBar.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            satisfactionBar.topAnchor.constraint(equalTo: dishLabel.bottomAnchor, constant: 4),
            satisfactionBar.widthAnchor.constraint(equalToConstant: 80),
            satisfactionBar.heightAnchor.constraint(equalToConstant: 4),
            satisfactionBar.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -10),

            satisfactionFill.topAnchor.constraint(equalTo: satisfactionBar.topAnchor),
            satisfactionFill.bottomAnchor.constraint(equalTo: satisfactionBar.bottomAnchor),
            satisfactionFill.leadingAnchor.constraint(equalTo: satisfactionBar.leadingAnchor),
            fillWidth,

            coinsLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            coinsLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),

            repLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            repLabel.topAnchor.constraint(equalTo: coinsLabel.bottomAnchor, constant: 4),

            sep.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            sep.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            sep.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            sep.heightAnchor.constraint(equalToConstant: 0.5),
        ])
    }
    required init?(coder: NSCoder) { fatalError() }

    func configure(with result: GameManager.CustomerResult) {
        if result.walkedOut {
            emojiLabel.text = "💨"
            nameLabel.text = result.customer.name
            dishLabel.text = "Walked out"
            coinsLabel.text = "+0 💰"
            repLabel.text = "\(result.reputationEarned) rep"
        } else {
            emojiLabel.text = result.customer.emoji
            nameLabel.text = result.customer.name
            let tip = result.tip > 0 ? " (+\(result.tip) tip)" : ""
            dishLabel.text = result.recipe?.name ?? "Simple Meal"
            coinsLabel.text = "+\(result.coinsEarned + result.tip) 💰\(tip)"
            repLabel.text = "\(result.reputationEarned >= 0 ? "+" : "")\(result.reputationEarned) rep"
        }

        let sat = result.satisfaction
        let color: UIColor
        if sat >= 80 { color = AbyssTheme.Color.neonGreen }
        else if sat >= 50 { color = AbyssTheme.Color.neonGold }
        else { color = AbyssTheme.Color.neonCrimson }

        satisfactionFill.backgroundColor = color
        satisfactionFill.layer.shadowColor = color.cgColor
        satisfactionFill.layer.shadowOpacity = 0.7
        fillWidth.constant = 80 * CGFloat(sat) / 100.0
    }
}
