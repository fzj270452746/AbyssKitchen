import UIKit

// MARK: - Single column scroll view
class SlotColumnView: UIView {

    private let items: [String]
    private var labels: [UILabel] = []
    private let itemHeight: CGFloat = 64
    var resultEmoji: String = ""

    init(items: [String]) {
        self.items = items
        super.init(frame: .zero)
        clipsToBounds = true
        backgroundColor = UIColor(red: 0.06, green: 0.03, blue: 0.12, alpha: 1)
        layer.cornerRadius = AbyssTheme.Radius.small
        layer.borderWidth = 1
        layer.borderColor = AbyssTheme.Color.neonViolet.withAlphaComponent(0.3).cgColor
        buildLabels()
    }
    required init?(coder: NSCoder) { fatalError() }

    private func buildLabels() {
        labels.forEach { $0.removeFromSuperview() }
        labels = []
        let repeated = items + items + items
        for (i, emoji) in repeated.enumerated() {
            let l = UILabel()
            l.text = emoji
            l.font = .systemFont(ofSize: 38)
            l.textAlignment = .center
            l.autoresizingMask = [.flexibleWidth]
            l.frame = CGRect(x: 0, y: CGFloat(i) * itemHeight, width: bounds.width > 0 ? bounds.width : 80, height: itemHeight)
            addSubview(l)
            labels.append(l)
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        if labels.isEmpty {
            buildLabels()
        } else {
            for l in labels { l.frame.size.width = bounds.width }
        }
    }

    func spin(targetIndex: Int, duration: TimeInterval, completion: @escaping () -> Void) {
        let totalItems = items.count
        resultEmoji = items[targetIndex % totalItems]
        let shift = -CGFloat(totalItems + targetIndex) * itemHeight
        UIView.animate(withDuration: duration, delay: 0,
                       usingSpringWithDamping: 0.82,
                       initialSpringVelocity: 0.6,
                       options: .curveEaseInOut) {
            for l in self.labels { l.frame.origin.y += shift }
        } completion: { _ in completion() }
    }

    func reset() {
        for (i, l) in labels.enumerated() {
            l.frame.origin.y = CGFloat(i) * itemHeight
        }
    }

    /// Flash the winning glow
    func flashWin(color: UIColor) {
        let flash = UIView(frame: bounds)
        flash.backgroundColor = color.withAlphaComponent(0.35)
        flash.layer.cornerRadius = AbyssTheme.Radius.small
        addSubview(flash)
        UIView.animate(withDuration: 0.25, animations: { flash.alpha = 0.9 }) { _ in
            UIView.animate(withDuration: 0.4) { flash.alpha = 0 } completion: { _ in
                flash.removeFromSuperview()
            }
        }
        // Border glow
        layer.borderColor = color.cgColor
        layer.borderWidth = 2
        layer.shadowColor = color.cgColor
        layer.shadowOffset = .zero
        layer.shadowRadius = 12
        layer.shadowOpacity = 0.9
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            UIView.animate(withDuration: 0.5) {
                self.layer.borderColor = AbyssTheme.Color.neonViolet.withAlphaComponent(0.3).cgColor
                self.layer.borderWidth = 1
                self.layer.shadowOpacity = 0
            }
        }
    }
}

// MARK: - Slot Machine View
class SlotMachineView: UIView {

    var onSpinComplete: (([Ingredient]) -> Void)?

    private let gm = GameManager.shared
    private var columns: [SlotColumnView] = []
    private var spinButton: NeonButton!
    private var spinsLabel: UILabel!
    private var isSpinning = false

    private let columnEmojis: [[String]] = {
        let all = GameDatabase.ingredients.map { $0.emoji }
        return [all, all, all]
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    required init?(coder: NSCoder) { fatalError() }

    private func setup() {
        // Card background
        backgroundColor = UIColor(red: 0.08, green: 0.04, blue: 0.16, alpha: 1)
        layer.cornerRadius = AbyssTheme.Radius.large
        layer.borderWidth = 1.5
        layer.borderColor = AbyssTheme.Color.neonViolet.withAlphaComponent(0.5).cgColor
        layer.shadowColor = AbyssTheme.Color.neonViolet.cgColor
        layer.shadowOffset = .zero
        layer.shadowRadius = 16
        layer.shadowOpacity = 0.4

        // Gradient overlay
        let grad = CAGradientLayer()
        grad.colors = [
            UIColor(red: 0.15, green: 0.08, blue: 0.28, alpha: 1).cgColor,
            UIColor(red: 0.06, green: 0.03, blue: 0.12, alpha: 1).cgColor
        ]
        grad.startPoint = CGPoint(x: 0, y: 0)
        grad.endPoint = CGPoint(x: 1, y: 1)
        grad.cornerRadius = AbyssTheme.Radius.large
        layer.insertSublayer(grad, at: 0)

        // Title
        let slotTitle = UILabel()
        slotTitle.text = "🎰  SLOT MACHINE"
        slotTitle.font = .systemFont(ofSize: 11, weight: .heavy)
        slotTitle.textColor = AbyssTheme.Color.neonViolet
        slotTitle.translatesAutoresizingMaskIntoConstraints = false
        let attr = NSAttributedString(string: "🎰  SLOT MACHINE", attributes: [.kern: 2.0])
        slotTitle.attributedText = attr

        // Column stack
        let colStack = UIStackView()
        colStack.axis = .horizontal
        colStack.spacing = 10
        colStack.distribution = .fillEqually
        colStack.translatesAutoresizingMaskIntoConstraints = false

        for emojis in columnEmojis {
            let col = SlotColumnView(items: emojis)
            col.translatesAutoresizingMaskIntoConstraints = false
            col.heightAnchor.constraint(equalToConstant: 64).isActive = true
            columns.append(col)
            colStack.addArrangedSubview(col)
        }

        // Separator lines (decorative)
        let leftLine = makeSeparatorLine()
        let rightLine = makeSeparatorLine()

        spinsLabel = UILabel()
        spinsLabel.textColor = AbyssTheme.Color.neonGold
        spinsLabel.font = .systemFont(ofSize: 12, weight: .semibold)
        spinsLabel.textAlignment = .center
        spinsLabel.translatesAutoresizingMaskIntoConstraints = false

        spinButton = NeonButton(
            title: "🎰   SPIN",
            gradient: AbyssTheme.Gradient.hellfire,
            glow: AbyssTheme.Color.neonCrimson,
            height: 46
        )
        spinButton.addTarget(self, action: #selector(spinTapped), for: .touchUpInside)

        [slotTitle, leftLine, colStack, rightLine, spinsLabel, spinButton].forEach { addSubview($0) }

        NSLayoutConstraint.activate([
            slotTitle.topAnchor.constraint(equalTo: topAnchor, constant: 14),
            slotTitle.centerXAnchor.constraint(equalTo: centerXAnchor),

            leftLine.topAnchor.constraint(equalTo: slotTitle.bottomAnchor, constant: 10),
            leftLine.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            leftLine.trailingAnchor.constraint(equalTo: slotTitle.leadingAnchor, constant: -8),
            leftLine.heightAnchor.constraint(equalToConstant: 1),
            leftLine.centerYAnchor.constraint(equalTo: slotTitle.centerYAnchor),

            rightLine.centerYAnchor.constraint(equalTo: slotTitle.centerYAnchor),
            rightLine.leadingAnchor.constraint(equalTo: slotTitle.trailingAnchor, constant: 8),
            rightLine.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            rightLine.heightAnchor.constraint(equalToConstant: 1),

            colStack.topAnchor.constraint(equalTo: slotTitle.bottomAnchor, constant: 14),
            colStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            colStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),

            spinsLabel.topAnchor.constraint(equalTo: colStack.bottomAnchor, constant: 10),
            spinsLabel.centerXAnchor.constraint(equalTo: centerXAnchor),

            spinButton.topAnchor.constraint(equalTo: spinsLabel.bottomAnchor, constant: 10),
            spinButton.centerXAnchor.constraint(equalTo: centerXAnchor),
            spinButton.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 0.55),
            spinButton.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -16),
        ])

        updateSpinsLabel()
    }

    private func makeSeparatorLine() -> UIView {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.backgroundColor = AbyssTheme.Color.neonViolet.withAlphaComponent(0.25)
        return v
    }

    func updateSpinsLabel() {
        let free = gm.freeSpinsLeft
        let coins = gm.save.coins
        if free > 0 {
            spinsLabel.text = "✨ \(free) free spins  ·  💰 \(coins)"
        } else {
            spinsLabel.text = "Extra spin: 20 💰  ·  Balance: \(coins)"
        }
        let canSpin = free > 0 || coins >= 20
        spinButton.isEnabled = canSpin
        spinButton.alpha = canSpin ? 1 : 0.35
    }

    @objc private func spinTapped() {
        guard !isSpinning else { return }
        guard let result = gm.spin() else { return }
        isSpinning = true
        spinButton.isEnabled = false

        columns.forEach { $0.reset() }

        let pool = GameDatabase.ingredients
        let group = DispatchGroup()

        for (i, col) in columns.enumerated() {
            let ingredient = result[i]
            let idx = pool.firstIndex(where: { $0.emoji == ingredient.emoji }) ?? 0
            group.enter()
            let delay = Double(i) * 0.18
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                col.spin(targetIndex: idx, duration: 1.1 + Double(i) * 0.25) {
                    group.leave()
                }
            }
        }

        group.notify(queue: .main) {
            self.isSpinning = false
            self.updateSpinsLabel()
            self.onSpinComplete?(result)
            if result[0].id == result[1].id && result[1].id == result[2].id {
                self.showTripleEffect(ingredient: result[0])
            }
        }
    }

    private func showTripleEffect(ingredient: Ingredient) {
        let glowColor: UIColor
        switch ingredient.rarity {
        case .legend: glowColor = AbyssTheme.Color.neonGold
        case .rare:   glowColor = AbyssTheme.Color.neonCyan
        case .common: glowColor = AbyssTheme.Color.neonGreen
        }

        columns.forEach { $0.flashWin(color: glowColor) }

        // Full card flash
        let flash = UIView(frame: bounds)
        flash.backgroundColor = glowColor.withAlphaComponent(0.2)
        flash.layer.cornerRadius = AbyssTheme.Radius.large
        addSubview(flash)
        UIView.animate(withDuration: 0.3, animations: { flash.alpha = 1 }) { _ in
            UIView.animate(withDuration: 0.5) { flash.alpha = 0 } completion: { _ in
                flash.removeFromSuperview()
            }
        }

        // Shake
        let shake = CAKeyframeAnimation(keyPath: "transform.translation.x")
        shake.values = [-6, 6, -4, 4, -2, 2, 0]
        shake.duration = 0.4
        shake.timingFunction = CAMediaTimingFunction(name: .easeOut)
        layer.add(shake, forKey: "shake")
    }
}
