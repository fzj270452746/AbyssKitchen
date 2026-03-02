import UIKit

// MARK: - Abyss Kitchen Design System
// 风格：暗黑地狱 × 霓虹赛博朋克 × 熔岩深渊

enum AbyssTheme {

    // MARK: - Colors
    enum Color {
        // Backgrounds
        static let void         = UIColor(red: 0.03, green: 0.02, blue: 0.06, alpha: 1) // 极深紫黑
        static let abyss        = UIColor(red: 0.06, green: 0.03, blue: 0.10, alpha: 1) // 深渊紫
        static let surface      = UIColor(red: 0.09, green: 0.06, blue: 0.16, alpha: 1) // 卡片背景
        static let surfaceHigh  = UIColor(red: 0.13, green: 0.09, blue: 0.22, alpha: 1) // 高亮卡片

        // Neon Accents
        static let neonCrimson  = UIColor(red: 1.00, green: 0.10, blue: 0.25, alpha: 1) // 血红霓虹
        static let neonViolet   = UIColor(red: 0.65, green: 0.10, blue: 1.00, alpha: 1) // 紫罗兰霓虹
        static let neonCyan     = UIColor(red: 0.00, green: 0.90, blue: 1.00, alpha: 1) // 青色霓虹
        static let neonGold     = UIColor(red: 1.00, green: 0.80, blue: 0.10, alpha: 1) // 熔金
        static let neonGreen    = UIColor(red: 0.20, green: 1.00, blue: 0.50, alpha: 1) // 毒液绿
        static let neonOrange   = UIColor(red: 1.00, green: 0.45, blue: 0.05, alpha: 1) // 熔岩橙

        // Text
        static let textPrimary  = UIColor(red: 0.95, green: 0.92, blue: 1.00, alpha: 1) // 近白紫
        static let textSecond   = UIColor(red: 0.60, green: 0.55, blue: 0.75, alpha: 1) // 暗紫灰
        static let textDim      = UIColor(red: 0.35, green: 0.30, blue: 0.50, alpha: 1) // 极暗

        // Rarity
        static let rarityCommon = UIColor(red: 0.55, green: 0.55, blue: 0.65, alpha: 1)
        static let rarityRare   = UIColor(red: 0.30, green: 0.70, blue: 1.00, alpha: 1)
        static let rarityLegend = UIColor(red: 1.00, green: 0.75, blue: 0.10, alpha: 1)

        // Satisfaction
        static let satHigh      = UIColor(red: 0.20, green: 1.00, blue: 0.50, alpha: 1)
        static let satMid       = UIColor(red: 1.00, green: 0.75, blue: 0.10, alpha: 1)
        static let satLow       = UIColor(red: 1.00, green: 0.15, blue: 0.25, alpha: 1)

        // Separator
        static let separator    = UIColor(red: 0.25, green: 0.18, blue: 0.40, alpha: 1)
    }

    // MARK: - Gradients
    enum Gradient {
        static let hellfire: [CGColor] = [
            UIColor(red: 0.80, green: 0.05, blue: 0.15, alpha: 1).cgColor,
            UIColor(red: 0.50, green: 0.05, blue: 0.80, alpha: 1).cgColor
        ]
        static let lava: [CGColor] = [
            UIColor(red: 0.90, green: 0.35, blue: 0.02, alpha: 1).cgColor,
            UIColor(red: 0.80, green: 0.05, blue: 0.20, alpha: 1).cgColor
        ]
        static let toxic: [CGColor] = [
            UIColor(red: 0.10, green: 0.80, blue: 0.30, alpha: 1).cgColor,
            UIColor(red: 0.05, green: 0.50, blue: 0.60, alpha: 1).cgColor
        ]
        static let void: [CGColor] = [
            UIColor(red: 0.35, green: 0.08, blue: 0.70, alpha: 1).cgColor,
            UIColor(red: 0.10, green: 0.05, blue: 0.30, alpha: 1).cgColor
        ]
        static let gold: [CGColor] = [
            UIColor(red: 1.00, green: 0.85, blue: 0.20, alpha: 1).cgColor,
            UIColor(red: 0.90, green: 0.50, blue: 0.05, alpha: 1).cgColor
        ]
        static let background: [CGColor] = [
            UIColor(red: 0.04, green: 0.02, blue: 0.10, alpha: 1).cgColor,
            UIColor(red: 0.08, green: 0.04, blue: 0.18, alpha: 1).cgColor,
            UIColor(red: 0.03, green: 0.02, blue: 0.08, alpha: 1).cgColor
        ]
    }

    // MARK: - Corner Radius
    enum Radius {
        static let small:  CGFloat = 8
        static let medium: CGFloat = 14
        static let large:  CGFloat = 20
        static let pill:   CGFloat = 26
    }
}

// MARK: - UIView Extensions
extension UIView {

    /// 添加渐变背景层
    @discardableResult
    func addGradientBackground(colors: [CGColor], startPoint: CGPoint = CGPoint(x: 0, y: 0), endPoint: CGPoint = CGPoint(x: 1, y: 1)) -> CAGradientLayer {
        let grad = CAGradientLayer()
        grad.colors = colors
        grad.startPoint = startPoint
        grad.endPoint = endPoint
        grad.frame = bounds
        layer.insertSublayer(grad, at: 0)
        return grad
    }

    /// 添加霓虹描边光晕
    func addNeonBorder(color: UIColor, width: CGFloat = 1.5, cornerRadius: CGFloat = 14) {
        layer.cornerRadius = cornerRadius
        layer.borderWidth = width
        layer.borderColor = color.withAlphaComponent(0.8).cgColor
        layer.shadowColor = color.cgColor
        layer.shadowOffset = .zero
        layer.shadowRadius = 8
        layer.shadowOpacity = 0.6
    }

    /// 添加内发光效果
    func addInnerGlow(color: UIColor) {
        let glow = CALayer()
        glow.frame = bounds.insetBy(dx: -4, dy: -4)
        glow.cornerRadius = layer.cornerRadius + 4
        glow.shadowColor = color.cgColor
        glow.shadowOffset = .zero
        glow.shadowRadius = 12
        glow.shadowOpacity = 0.4
        glow.backgroundColor = UIColor.clear.cgColor
        layer.insertSublayer(glow, at: 0)
    }

    /// 脉冲动画
    func startPulseAnimation(scale: CGFloat = 1.04, duration: TimeInterval = 1.6) {
        let pulse = CABasicAnimation(keyPath: "transform.scale")
        pulse.fromValue = 1.0
        pulse.toValue = scale
        pulse.duration = duration
        pulse.autoreverses = true
        pulse.repeatCount = .infinity
        pulse.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        layer.add(pulse, forKey: "pulse")
    }

    /// 停止脉冲
    func stopPulseAnimation() {
        layer.removeAnimation(forKey: "pulse")
    }

    /// 霓虹闪烁动画
    func startGlowFlicker(color: UIColor) {
        let flicker = CABasicAnimation(keyPath: "shadowOpacity")
        flicker.fromValue = 0.3
        flicker.toValue = 0.9
        flicker.duration = 0.8 + Double.random(in: 0...0.4)
        flicker.autoreverses = true
        flicker.repeatCount = .infinity
        layer.shadowColor = color.cgColor
        layer.shadowOffset = .zero
        layer.shadowRadius = 10
        layer.add(flicker, forKey: "flicker")
    }
}

// MARK: - Gradient Button
class NeonButton: UIButton {

    private var gradientLayer: CAGradientLayer?
    private var glowColor: UIColor = AbyssTheme.Color.neonCrimson

    convenience init(title: String, gradient: [CGColor], glow: UIColor, height: CGFloat = 52) {
        self.init(type: .system)
        self.glowColor = glow
        setTitle(title, for: .normal)
        setTitleColor(AbyssTheme.Color.textPrimary, for: .normal)
        titleLabel?.font = .systemFont(ofSize: 17, weight: .bold)
        layer.cornerRadius = AbyssTheme.Radius.medium
        clipsToBounds = false
        translatesAutoresizingMaskIntoConstraints = false
        heightAnchor.constraint(equalToConstant: height).isActive = true

        // Gradient fill
        let grad = CAGradientLayer()
        grad.colors = gradient
        grad.startPoint = CGPoint(x: 0, y: 0)
        grad.endPoint = CGPoint(x: 1, y: 1)
        grad.cornerRadius = AbyssTheme.Radius.medium
        layer.insertSublayer(grad, at: 0)
        gradientLayer = grad

        // Neon glow
        layer.shadowColor = glow.cgColor
        layer.shadowOffset = .zero
        layer.shadowRadius = 10
        layer.shadowOpacity = 0.7
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer?.frame = bounds
    }

    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.1) {
                self.alpha = self.isHighlighted ? 0.75 : 1.0
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.97, y: 0.97) : .identity
            }
        }
    }
}

// MARK: - Gradient Card View
class AbyssCard: UIView {

    private var gradientLayer: CAGradientLayer?

    init(cornerRadius: CGFloat = AbyssTheme.Radius.large) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        layer.cornerRadius = cornerRadius
        layer.masksToBounds = false

        let grad = CAGradientLayer()
        grad.colors = [
            UIColor(red: 0.12, green: 0.08, blue: 0.22, alpha: 1).cgColor,
            UIColor(red: 0.07, green: 0.04, blue: 0.14, alpha: 1).cgColor
        ]
        grad.startPoint = CGPoint(x: 0, y: 0)
        grad.endPoint = CGPoint(x: 1, y: 1)
        grad.cornerRadius = cornerRadius
        layer.insertSublayer(grad, at: 0)
        gradientLayer = grad

        // Subtle border
        layer.borderWidth = 1
        layer.borderColor = UIColor(red: 0.40, green: 0.20, blue: 0.70, alpha: 0.4).cgColor
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer?.frame = bounds
    }
}

// MARK: - Particle Emitter Helper
class AbyssParticleView: UIView {

    private var emitter: CAEmitterLayer?

    func startEmitting(color: UIColor = AbyssTheme.Color.neonViolet) {
        let e = CAEmitterLayer()
        e.emitterPosition = CGPoint(x: bounds.midX, y: bounds.maxY + 10)
        e.emitterSize = CGSize(width: bounds.width, height: 1)
        e.emitterShape = .line
        e.renderMode = .additive

        let cell = CAEmitterCell()
        cell.birthRate = 6
        cell.lifetime = 4.0
        cell.velocity = 40
        cell.velocityRange = 20
        cell.emissionLongitude = -.pi / 2
        cell.emissionRange = .pi / 6
        cell.scale = 0.04
        cell.scaleRange = 0.03
        cell.alphaSpeed = -0.25
        cell.color = color.cgColor
        cell.contents = UIImage.circle(diameter: 8, color: .white)?.cgImage

        e.emitterCells = [cell]
        layer.addSublayer(e)
        emitter = e
    }

    func stopEmitting() {
        emitter?.birthRate = 0
    }
}

extension UIImage {
    static func circle(diameter: CGFloat, color: UIColor) -> UIImage? {
        let size = CGSize(width: diameter, height: diameter)
        UIGraphicsBeginImageContextWithOptions(size, false, 0)
        defer { UIGraphicsEndImageContext() }
        guard let ctx = UIGraphicsGetCurrentContext() else { return nil }
        ctx.setFillColor(color.cgColor)
        ctx.fillEllipse(in: CGRect(origin: .zero, size: size))
        return UIGraphicsGetImageFromCurrentImageContext()
    }
}

// MARK: - Section Header Label
class AbyssSectionHeader: UILabel {
    init(text: String) {
        super.init(frame: .zero)
        self.text = text.uppercased()
        font = .systemFont(ofSize: 11, weight: .heavy)
        textColor = AbyssTheme.Color.neonViolet.withAlphaComponent(0.9)
        letterSpacing(2.0)
        translatesAutoresizingMaskIntoConstraints = false
    }
    required init?(coder: NSCoder) { fatalError() }

    private func letterSpacing(_ spacing: CGFloat) {
        guard let t = text else { return }
        let attr = NSAttributedString(string: t, attributes: [.kern: spacing])
        attributedText = attr
    }
}

// MARK: - Animated Background View
class AbyssBackgroundView: UIView {

    private var gradLayer: CAGradientLayer?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        let grad = CAGradientLayer()
        grad.type = .radial
        grad.colors = AbyssTheme.Gradient.background
        grad.locations = [0, 0.5, 1]
        grad.startPoint = CGPoint(x: 0.5, y: 0.3)
        grad.endPoint = CGPoint(x: 1.2, y: 1.2)
        grad.frame = bounds
        layer.insertSublayer(grad, at: 0)
        gradLayer = grad

        // Subtle animated shift
        let anim = CABasicAnimation(keyPath: "startPoint")
        anim.fromValue = CGPoint(x: 0.4, y: 0.2)
        anim.toValue = CGPoint(x: 0.6, y: 0.4)
        anim.duration = 6
        anim.autoreverses = true
        anim.repeatCount = .infinity
        anim.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        grad.add(anim, forKey: "bgShift")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradLayer?.frame = bounds
    }
}
