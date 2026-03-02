import UIKit

class HomeViewController: UIViewController {

    private let gm = GameManager.shared

    // MARK: - Background
    private let bgView = AbyssBackgroundView()

    // MARK: - Header
    private let headerCard: AbyssCard = {
        let c = AbyssCard(cornerRadius: AbyssTheme.Radius.large)
        c.layer.borderColor = AbyssTheme.Color.neonCrimson.withAlphaComponent(0.35).cgColor
        return c
    }()

    private let restaurantEmojiLabel: UILabel = {
        let l = UILabel()
        l.text = "🏚️"
        l.font = .systemFont(ofSize: 52)
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let titleLabel: UILabel = {
        let l = UILabel()
        l.text = "Abyss Kitchen"
        l.font = .systemFont(ofSize: 32, weight: .heavy)
        l.textColor = AbyssTheme.Color.textPrimary
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        l.layer.shadowColor = AbyssTheme.Color.neonCrimson.cgColor
        l.layer.shadowOffset = .zero
        l.layer.shadowRadius = 10
        l.layer.shadowOpacity = 0.7
        return l
    }()

    private let levelBadge: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.layer.cornerRadius = 12
        v.layer.borderWidth = 1
        v.layer.borderColor = AbyssTheme.Color.neonGold.withAlphaComponent(0.6).cgColor
        v.layer.shadowColor = AbyssTheme.Color.neonGold.cgColor
        v.layer.shadowOffset = .zero
        v.layer.shadowRadius = 6
        v.layer.shadowOpacity = 0.5
        v.backgroundColor = UIColor(red: 0.18, green: 0.12, blue: 0.04, alpha: 1)
        return v
    }()

    private let levelLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 13, weight: .bold)
        l.textColor = AbyssTheme.Color.neonGold
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let dayLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 12, weight: .medium)
        l.textColor = AbyssTheme.Color.textSecond
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    // MARK: - Reputation Bar
    private let repCard: AbyssCard = {
        let c = AbyssCard(cornerRadius: AbyssTheme.Radius.medium)
        c.layer.borderColor = AbyssTheme.Color.neonViolet.withAlphaComponent(0.3).cgColor
        return c
    }()

    private let repTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "REPUTATION"
        l.font = .systemFont(ofSize: 10, weight: .heavy)
        l.textColor = AbyssTheme.Color.neonViolet
        l.translatesAutoresizingMaskIntoConstraints = false
        let attr = NSAttributedString(string: "REPUTATION", attributes: [.kern: 2.0])
        l.attributedText = attr
        return l
    }()

    private let repValueLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 12, weight: .semibold)
        l.textColor = AbyssTheme.Color.textSecond
        l.textAlignment = .right
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let repTrack: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.backgroundColor = UIColor(white: 0.12, alpha: 1)
        v.layer.cornerRadius = 5
        return v
    }()

    private let repFill: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.layer.cornerRadius = 5
        v.layer.shadowColor = AbyssTheme.Color.neonViolet.cgColor
        v.layer.shadowOffset = .zero
        v.layer.shadowRadius = 6
        v.layer.shadowOpacity = 0.8
        return v
    }()

    private var repFillWidth: NSLayoutConstraint!
    private var repFillGrad: CAGradientLayer?

    // MARK: - Buttons
    private lazy var startButton = NeonButton(
        title: "⚔️   START TODAY",
        gradient: AbyssTheme.Gradient.hellfire,
        glow: AbyssTheme.Color.neonCrimson,
        height: 58
    )
    private lazy var recipeButton = NeonButton(
        title: "📖   RECIPE BOOK",
        gradient: AbyssTheme.Gradient.void,
        glow: AbyssTheme.Color.neonViolet,
        height: 52
    )
    private lazy var tutorialButton = NeonButton(
        title: "❓   HOW TO PLAY",
        gradient: AbyssTheme.Gradient.toxic,
        glow: AbyssTheme.Color.neonGreen,
        height: 52
    )
    private lazy var settingsButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("⚙️   Settings", for: .normal)
        b.setTitleColor(AbyssTheme.Color.textSecond, for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 15, weight: .medium)
        b.translatesAutoresizingMaskIntoConstraints = false
        b.heightAnchor.constraint(equalToConstant: 40).isActive = true
        return b
    }()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackground()
        setupUI()
        addTargets()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateStats()
        animateEntrance()
    }

    // MARK: - Setup
    private func setupBackground() {
        bgView.frame = view.bounds
        bgView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(bgView)
    }

    private func setupUI() {
        // Rep fill gradient
        let grad = CAGradientLayer()
        grad.colors = AbyssTheme.Gradient.void
        grad.startPoint = CGPoint(x: 0, y: 0.5)
        grad.endPoint = CGPoint(x: 1, y: 0.5)
        grad.cornerRadius = 5
        repFill.layer.insertSublayer(grad, at: 0)
        repFillGrad = grad

        // Level badge inner
        levelBadge.addSubview(levelLabel)
        NSLayoutConstraint.activate([
            levelLabel.topAnchor.constraint(equalTo: levelBadge.topAnchor, constant: 5),
            levelLabel.bottomAnchor.constraint(equalTo: levelBadge.bottomAnchor, constant: -5),
            levelLabel.leadingAnchor.constraint(equalTo: levelBadge.leadingAnchor, constant: 12),
            levelLabel.trailingAnchor.constraint(equalTo: levelBadge.trailingAnchor, constant: -12),
        ])

        // Rep card inner
        repTrack.addSubview(repFill)
        [repTitleLabel, repValueLabel, repTrack, dayLabel].forEach { repCard.addSubview($0) }

        // Header card inner
        [restaurantEmojiLabel, titleLabel, levelBadge].forEach { headerCard.addSubview($0) }

        // Button stack
        let mainStack = UIStackView(arrangedSubviews: [startButton, recipeButton, tutorialButton, settingsButton])
        mainStack.axis = .vertical
        mainStack.spacing = 12
        mainStack.translatesAutoresizingMaskIntoConstraints = false

        [headerCard, repCard, mainStack].forEach { view.addSubview($0) }

        NSLayoutConstraint.activate([
            // Header card
            headerCard.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            headerCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            headerCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            restaurantEmojiLabel.topAnchor.constraint(equalTo: headerCard.topAnchor, constant: 20),
            restaurantEmojiLabel.centerXAnchor.constraint(equalTo: headerCard.centerXAnchor),

            titleLabel.topAnchor.constraint(equalTo: restaurantEmojiLabel.bottomAnchor, constant: 8),
            titleLabel.centerXAnchor.constraint(equalTo: headerCard.centerXAnchor),

            levelBadge.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 10),
            levelBadge.centerXAnchor.constraint(equalTo: headerCard.centerXAnchor),
            levelBadge.bottomAnchor.constraint(equalTo: headerCard.bottomAnchor, constant: -20),

            // Rep card
            repCard.topAnchor.constraint(equalTo: headerCard.bottomAnchor, constant: 14),
            repCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            repCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            repTitleLabel.topAnchor.constraint(equalTo: repCard.topAnchor, constant: 14),
            repTitleLabel.leadingAnchor.constraint(equalTo: repCard.leadingAnchor, constant: 16),

            repValueLabel.centerYAnchor.constraint(equalTo: repTitleLabel.centerYAnchor),
            repValueLabel.trailingAnchor.constraint(equalTo: repCard.trailingAnchor, constant: -16),

            repTrack.topAnchor.constraint(equalTo: repTitleLabel.bottomAnchor, constant: 8),
            repTrack.leadingAnchor.constraint(equalTo: repCard.leadingAnchor, constant: 16),
            repTrack.trailingAnchor.constraint(equalTo: repCard.trailingAnchor, constant: -16),
            repTrack.heightAnchor.constraint(equalToConstant: 10),

            repFill.topAnchor.constraint(equalTo: repTrack.topAnchor),
            repFill.bottomAnchor.constraint(equalTo: repTrack.bottomAnchor),
            repFill.leadingAnchor.constraint(equalTo: repTrack.leadingAnchor),

            dayLabel.topAnchor.constraint(equalTo: repTrack.bottomAnchor, constant: 8),
            dayLabel.centerXAnchor.constraint(equalTo: repCard.centerXAnchor),
            dayLabel.bottomAnchor.constraint(equalTo: repCard.bottomAnchor, constant: -12),

            // Button stack
            mainStack.topAnchor.constraint(equalTo: repCard.bottomAnchor, constant: 28),
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
        ])

        repFillWidth = repFill.widthAnchor.constraint(equalToConstant: 0)
        repFillWidth.isActive = true
    }

    private func updateStats() {
        let s = gm.save
        levelLabel.text = "Lv.\(s.restaurantLevel)  ·  💰 \(s.coins) coins"
        let next = gm.reputationForNextLevel()
        repValueLabel.text = "\(s.reputation) / \(next)"
        dayLabel.text = "Day \(s.currentDay)  ·  Next level: Lv.\(s.restaurantLevel + 1)"

        // Animate rep bar
        view.layoutIfNeeded()
        let trackW = repTrack.bounds.width > 0 ? repTrack.bounds.width : (view.bounds.width - 72)
        let progress = next > 0 ? CGFloat(s.reputation) / CGFloat(next) : 1.0
        let fillW = min(progress, 1.0) * trackW
        repFillWidth.constant = fillW
        repFillGrad?.frame = CGRect(x: 0, y: 0, width: fillW, height: 10)
        UIView.animate(withDuration: 0.8, delay: 0.2, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.3) {
            self.view.layoutIfNeeded()
        }
    }

    private func addTargets() {
        startButton.addTarget(self, action: #selector(startGame), for: .touchUpInside)
        recipeButton.addTarget(self, action: #selector(openRecipes), for: .touchUpInside)
        tutorialButton.addTarget(self, action: #selector(openTutorial), for: .touchUpInside)
        settingsButton.addTarget(self, action: #selector(openSettings), for: .touchUpInside)
    }

    private func animateEntrance() {
        let views: [UIView] = [headerCard, repCard]
        views.enumerated().forEach { i, v in
            v.alpha = 0
            v.transform = CGAffineTransform(translationX: 0, y: -20)
            UIView.animate(withDuration: 0.5, delay: Double(i) * 0.1, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.3) {
                v.alpha = 1
                v.transform = .identity
            }
        }
    }

    // MARK: - Actions
    @objc private func startGame() {
        gm.startNewDay()
        navigationController?.pushViewController(GameViewController(), animated: true)
    }
    @objc private func openRecipes() {
        navigationController?.pushViewController(RecipeBookViewController(), animated: true)
    }
    @objc private func openTutorial() {
        navigationController?.pushViewController(TutorialViewController(), animated: true)
    }
    @objc private func openSettings() {
        navigationController?.pushViewController(SettingsViewController(), animated: true)
    }
}
