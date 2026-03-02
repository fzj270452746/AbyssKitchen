import UIKit

class TutorialViewController: UIViewController {

    private let pages: [(emoji: String, title: String, body: String, accent: UIColor)] = [
        ("🏚️", "Welcome to the Abyss",
         "Run a monster restaurant deep in the dungeon.\nServe terrifying guests every day, earn reputation to level up, and unlock legendary ingredients, cursed recipes, and fearsome guest types.",
         AbyssTheme.Color.neonViolet),
        ("🎰", "The Ingredient Slot Machine",
         "Spin the slot machine before each day to conjure ingredients from the void.\nYou get 3 free spins per day. Extra spins cost 20 coins.\nLand three of a kind for a bonus reward!",
         AbyssTheme.Color.neonCrimson),
        ("👺", "Guest Preferences",
         "Each guest has preferred ingredient types.\nDishes containing preferred ingredients boost satisfaction.\nThe Dragon VIP requires Dragon Heart — or they walk out and you lose reputation!",
         AbyssTheme.Color.neonOrange),
        ("🍳", "Cooking & Assignment",
         "Assign your ingredients to guests before opening.\nEach dish uses 1–2 ingredients. The system auto-matches recipes.\nIf ingredients are short, serve a Simple Meal (lower satisfaction).",
         AbyssTheme.Color.neonGreen),
        ("⭐", "Growth & Prestige",
         "Guests with ≥80% satisfaction leave a tip.\nAccumulate reputation to level up your restaurant.\nLeveling up unlocks new ingredients, guests, and recipes — the abyss goes deeper!",
         AbyssTheme.Color.neonGold),
    ]

    private var currentPage = 0
    private let bgView = AbyssBackgroundView()
    private var pageCard: AbyssCard!
    private var emojiContainer: UIView!
    private var emojiLabel: UILabel!
    private var accentLine: UIView!
    private var titleLabel: UILabel!
    private var bodyLabel: UILabel!
    private var dotStack: UIStackView!
    private var dots: [UIView] = []
    private var nextButton: NeonButton!
    private var backButton: UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackground()
        setupUI()
        updatePage(animated: false)
    }

    private func setupBackground() {
        bgView.frame = view.bounds
        bgView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(bgView)
    }

    private func setupUI() {
        // Close button
        let closeBtn = UIButton(type: .system)
        closeBtn.setTitle("← Back", for: .normal)
        closeBtn.setTitleColor(AbyssTheme.Color.textSecond, for: .normal)
        closeBtn.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        closeBtn.translatesAutoresizingMaskIntoConstraints = false
        closeBtn.addTarget(self, action: #selector(goBack), for: .touchUpInside)

        let titleNav = UILabel()
        titleNav.text = "HOW TO PLAY"
        titleNav.font = .systemFont(ofSize: 11, weight: .heavy)
        titleNav.textColor = AbyssTheme.Color.neonGreen
        titleNav.textAlignment = .center
        titleNav.translatesAutoresizingMaskIntoConstraints = false
        titleNav.attributedText = NSAttributedString(string: "HOW TO PLAY", attributes: [.kern: 2.5])

        // Page card
        pageCard = AbyssCard(cornerRadius: AbyssTheme.Radius.large)

        // Emoji container (glowing circle)
        emojiContainer = UIView()
        emojiContainer.translatesAutoresizingMaskIntoConstraints = false
        emojiContainer.layer.cornerRadius = 50
        emojiContainer.backgroundColor = UIColor(red: 0.12, green: 0.07, blue: 0.22, alpha: 1)
        emojiContainer.layer.borderWidth = 1.5

        emojiLabel = UILabel()
        emojiLabel.font = .systemFont(ofSize: 56)
        emojiLabel.textAlignment = .center
        emojiLabel.translatesAutoresizingMaskIntoConstraints = false
        emojiContainer.addSubview(emojiLabel)

        // Accent line
        accentLine = UIView()
        accentLine.translatesAutoresizingMaskIntoConstraints = false
        accentLine.layer.cornerRadius = 2

        titleLabel = UILabel()
        titleLabel.font = .systemFont(ofSize: 24, weight: .heavy)
        titleLabel.textColor = AbyssTheme.Color.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        bodyLabel = UILabel()
        bodyLabel.font = .systemFont(ofSize: 15, weight: .regular)
        bodyLabel.textColor = AbyssTheme.Color.textSecond
        bodyLabel.textAlignment = .center
        bodyLabel.numberOfLines = 0
        bodyLabel.lineBreakMode = .byWordWrapping
        bodyLabel.translatesAutoresizingMaskIntoConstraints = false

        [emojiContainer, accentLine, titleLabel, bodyLabel].forEach { pageCard.addSubview($0) }

        // Dot indicators
        dotStack = UIStackView()
        dotStack.axis = .horizontal
        dotStack.spacing = 8
        dotStack.translatesAutoresizingMaskIntoConstraints = false
        for _ in pages {
            let dot = UIView()
            dot.translatesAutoresizingMaskIntoConstraints = false
            dot.layer.cornerRadius = 4
            dot.widthAnchor.constraint(equalToConstant: 8).isActive = true
            dot.heightAnchor.constraint(equalToConstant: 8).isActive = true
            dots.append(dot)
            dotStack.addArrangedSubview(dot)
        }

        // Navigation buttons
        nextButton = NeonButton(
            title: "Next  →",
            gradient: AbyssTheme.Gradient.void,
            glow: AbyssTheme.Color.neonViolet,
            height: 52
        )
        nextButton.addTarget(self, action: #selector(nextPage), for: .touchUpInside)

        backButton = UIButton(type: .system)
        backButton.setTitle("← Previous", for: .normal)
        backButton.setTitleColor(AbyssTheme.Color.textSecond, for: .normal)
        backButton.titleLabel?.font = .systemFont(ofSize: 15, weight: .medium)
        backButton.translatesAutoresizingMaskIntoConstraints = false
        backButton.addTarget(self, action: #selector(prevPage), for: .touchUpInside)

        [closeBtn, titleNav, pageCard, dotStack, backButton, nextButton].forEach { view.addSubview($0) }

        NSLayoutConstraint.activate([
            closeBtn.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            closeBtn.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),

            titleNav.centerYAnchor.constraint(equalTo: closeBtn.centerYAnchor),
            titleNav.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            pageCard.topAnchor.constraint(equalTo: closeBtn.bottomAnchor, constant: 20),
            pageCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            pageCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            emojiContainer.topAnchor.constraint(equalTo: pageCard.topAnchor, constant: 32),
            emojiContainer.centerXAnchor.constraint(equalTo: pageCard.centerXAnchor),
            emojiContainer.widthAnchor.constraint(equalToConstant: 100),
            emojiContainer.heightAnchor.constraint(equalToConstant: 100),

            emojiLabel.centerXAnchor.constraint(equalTo: emojiContainer.centerXAnchor),
            emojiLabel.centerYAnchor.constraint(equalTo: emojiContainer.centerYAnchor),

            accentLine.topAnchor.constraint(equalTo: emojiContainer.bottomAnchor, constant: 20),
            accentLine.centerXAnchor.constraint(equalTo: pageCard.centerXAnchor),
            accentLine.widthAnchor.constraint(equalToConstant: 40),
            accentLine.heightAnchor.constraint(equalToConstant: 3),

            titleLabel.topAnchor.constraint(equalTo: accentLine.bottomAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: pageCard.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: pageCard.trailingAnchor, constant: -20),

            bodyLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 14),
            bodyLabel.leadingAnchor.constraint(equalTo: pageCard.leadingAnchor, constant: 24),
            bodyLabel.trailingAnchor.constraint(equalTo: pageCard.trailingAnchor, constant: -24),
            bodyLabel.bottomAnchor.constraint(equalTo: pageCard.bottomAnchor, constant: -32),

            dotStack.topAnchor.constraint(equalTo: pageCard.bottomAnchor, constant: 20),
            dotStack.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            nextButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            nextButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            nextButton.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.65),

            backButton.bottomAnchor.constraint(equalTo: nextButton.topAnchor, constant: -12),
            backButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        ])
    }

    private func updatePage(animated: Bool) {
        let p = pages[currentPage]
        let accent = p.accent

        let update = {
            self.emojiLabel.text = p.emoji
            self.titleLabel.text = p.title
            self.bodyLabel.text = p.body

            // Accent color updates
            self.emojiContainer.layer.borderColor = accent.withAlphaComponent(0.6).cgColor
            self.emojiContainer.layer.shadowColor = accent.cgColor
            self.emojiContainer.layer.shadowOffset = .zero
            self.emojiContainer.layer.shadowRadius = 16
            self.emojiContainer.layer.shadowOpacity = 0.7
            self.accentLine.backgroundColor = accent
            self.accentLine.layer.shadowColor = accent.cgColor
            self.accentLine.layer.shadowOffset = .zero
            self.accentLine.layer.shadowRadius = 6
            self.accentLine.layer.shadowOpacity = 0.8
            self.pageCard.layer.borderColor = accent.withAlphaComponent(0.3).cgColor

            // Dots
            for (i, dot) in self.dots.enumerated() {
                if i == self.currentPage {
                    dot.backgroundColor = accent
                    dot.layer.shadowColor = accent.cgColor
                    dot.layer.shadowOffset = .zero
                    dot.layer.shadowRadius = 4
                    dot.layer.shadowOpacity = 0.8
                    UIView.animate(withDuration: 0.3) {
                        dot.transform = CGAffineTransform(scaleX: 1.5, y: 1.5)
                    }
                } else {
                    dot.backgroundColor = AbyssTheme.Color.textDim
                    dot.layer.shadowOpacity = 0
                    UIView.animate(withDuration: 0.3) {
                        dot.transform = .identity
                    }
                }
            }

            let isLast = self.currentPage == self.pages.count - 1
            self.nextButton.setTitle(isLast ? "🎮  Start Playing!" : "Next  →", for: .normal)
            self.backButton.isHidden = self.currentPage == 0
        }

        if animated {
            UIView.transition(with: pageCard, duration: 0.35, options: .transitionCrossDissolve, animations: update)
        } else {
            update()
        }

        // Emoji bounce
        emojiLabel.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
        UIView.animate(withDuration: 0.5, delay: animated ? 0.1 : 0,
                       usingSpringWithDamping: 0.6, initialSpringVelocity: 0.8) {
            self.emojiLabel.transform = .identity
        }
    }

    @objc private func nextPage() {
        if currentPage < pages.count - 1 {
            currentPage += 1
            updatePage(animated: true)
        } else {
            navigationController?.popViewController(animated: true)
        }
    }

    @objc private func prevPage() {
        guard currentPage > 0 else { return }
        currentPage -= 1
        updatePage(animated: true)
    }

    @objc private func goBack() {
        navigationController?.popViewController(animated: true)
    }
}
