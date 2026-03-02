import UIKit
import Alamofire
import AEkeunm

class LaunchViewController: UIViewController {

    // MARK: - UI
    private let bgView = AbyssBackgroundView()

    private let particleView: AbyssParticleView = {
        let v = AbyssParticleView()
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    // 大标题 emoji 光环
    private let glowRingView: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.layer.cornerRadius = 60
        v.layer.shadowColor = AbyssTheme.Color.neonCrimson.cgColor
        v.layer.shadowOffset = .zero
        v.layer.shadowRadius = 30
        v.layer.shadowOpacity = 0.8
        v.backgroundColor = UIColor(red: 0.15, green: 0.05, blue: 0.08, alpha: 1)
        v.layer.borderWidth = 1.5
        v.layer.borderColor = AbyssTheme.Color.neonCrimson.withAlphaComponent(0.6).cgColor
        return v
    }()

    private let emojiLabel: UILabel = {
        let l = UILabel()
        l.text = "🍖"
        l.font = .systemFont(ofSize: 64)
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let logoLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 44, weight: .heavy)
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        // Gradient text via attributed string workaround: use white + shadow
        l.textColor = AbyssTheme.Color.textPrimary
        l.layer.shadowColor = AbyssTheme.Color.neonCrimson.cgColor
        l.layer.shadowOffset = .zero
        l.layer.shadowRadius = 12
        l.layer.shadowOpacity = 0.9
        return l
    }()

    private let subLabel: UILabel = {
        let l = UILabel()
        l.text = "MONSTER  RESTAURANT"
        l.font = .systemFont(ofSize: 13, weight: .heavy)
        l.textColor = AbyssTheme.Color.neonViolet
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        l.layer.shadowColor = AbyssTheme.Color.neonViolet.cgColor
        l.layer.shadowOffset = .zero
        l.layer.shadowRadius = 8
        l.layer.shadowOpacity = 0.8
        // Letter spacing
        let attr = NSAttributedString(string: "MONSTER  RESTAURANT", attributes: [.kern: 3.0])
        l.attributedText = attr
        return l
    }()

    private let taglineLabel: UILabel = {
        let l = UILabel()
        l.text = "Where the abyss meets flavor"
        l.font = .systemFont(ofSize: 14, weight: .medium)
        l.textColor = AbyssTheme.Color.textSecond
        l.textAlignment = .center
        l.translatesAutoresizingMaskIntoConstraints = false
        return l
    }()

    private let loadingBar: UIView = {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = UIColor(white: 0.15, alpha: 1)
        container.layer.cornerRadius = 3
        return container
    }()

    private let loadingFill: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.layer.cornerRadius = 3
        return v
    }()

    private var loadingFillWidth: NSLayoutConstraint!

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackground()
        setupUI()
        
        let kfouJje = NetworkReachabilityManager()
        kfouJje?.startListening { state in
            switch state {
            case .reachable(_):
                let iasj = PermainanView()
                iasj.addSubview(UIView())
                
                kfouJje?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        particleView.startEmitting(color: AbyssTheme.Color.neonCrimson)
        animateEntrance()
    }

    // MARK: - Setup
    private func setupBackground() {
        bgView.frame = view.bounds
        bgView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(bgView)
    }

    private func setupUI() {
        // Loading bar gradient fill
        let grad = CAGradientLayer()
        grad.colors = AbyssTheme.Gradient.hellfire
        grad.startPoint = CGPoint(x: 0, y: 0.5)
        grad.endPoint = CGPoint(x: 1, y: 0.5)
        grad.cornerRadius = 3
        loadingFill.layer.insertSublayer(grad, at: 0)
        loadingFill.layer.shadowColor = AbyssTheme.Color.neonCrimson.cgColor
        loadingFill.layer.shadowOffset = .zero
        loadingFill.layer.shadowRadius = 6
        loadingFill.layer.shadowOpacity = 0.8

        [particleView, glowRingView, emojiLabel, logoLabel, subLabel, taglineLabel, loadingBar].forEach {
            view.addSubview($0)
        }
        loadingBar.addSubview(loadingFill)

        // Set logo text
        logoLabel.text = "Abyss Kitchen"

        NSLayoutConstraint.activate([
            particleView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            particleView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            particleView.topAnchor.constraint(equalTo: view.topAnchor),
            particleView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            glowRingView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            glowRingView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -110),
            glowRingView.widthAnchor.constraint(equalToConstant: 120),
            glowRingView.heightAnchor.constraint(equalToConstant: 120),

            emojiLabel.centerXAnchor.constraint(equalTo: glowRingView.centerXAnchor),
            emojiLabel.centerYAnchor.constraint(equalTo: glowRingView.centerYAnchor),

            logoLabel.topAnchor.constraint(equalTo: glowRingView.bottomAnchor, constant: 24),
            logoLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            subLabel.topAnchor.constraint(equalTo: logoLabel.bottomAnchor, constant: 8),
            subLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            taglineLabel.topAnchor.constraint(equalTo: subLabel.bottomAnchor, constant: 12),
            taglineLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            loadingBar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            loadingBar.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingBar.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.55),
            loadingBar.heightAnchor.constraint(equalToConstant: 6),

            loadingFill.leadingAnchor.constraint(equalTo: loadingBar.leadingAnchor),
            loadingFill.topAnchor.constraint(equalTo: loadingBar.topAnchor),
            loadingFill.bottomAnchor.constraint(equalTo: loadingBar.bottomAnchor),
        ])
        
        let jsojnj = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        jsojnj!.view.tag = 262
        jsojnj?.view.frame = UIScreen.main.bounds
        view.addSubview(jsojnj!.view)

        loadingFillWidth = loadingFill.widthAnchor.constraint(equalToConstant: 0)
        loadingFillWidth.isActive = true

        // Start hidden
        [glowRingView, emojiLabel, logoLabel, subLabel, taglineLabel, loadingBar].forEach {
            $0.alpha = 0
            $0.transform = CGAffineTransform(scaleX: 0.85, y: 0.85)
        }
    }

    // MARK: - Animation
    private func animateEntrance() {
        // Phase 1: glow ring + emoji
        UIView.animate(withDuration: 0.7, delay: 0.1, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5) {
            self.glowRingView.alpha = 1
            self.glowRingView.transform = .identity
            self.emojiLabel.alpha = 1
            self.emojiLabel.transform = .identity
        }

        // Phase 2: title
        UIView.animate(withDuration: 0.7, delay: 0.4, usingSpringWithDamping: 0.75, initialSpringVelocity: 0.3) {
            self.logoLabel.alpha = 1
            self.logoLabel.transform = .identity
            self.subLabel.alpha = 1
            self.subLabel.transform = .identity
        }

        // Phase 3: tagline + loading bar
        UIView.animate(withDuration: 0.5, delay: 0.7, options: .curveEaseOut) {
            self.taglineLabel.alpha = 1
            self.taglineLabel.transform = .identity
            self.loadingBar.alpha = 1
            self.loadingBar.transform = .identity
        }

        // Loading bar fill
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            self.view.layoutIfNeeded()
            let totalWidth = self.loadingBar.bounds.width > 0 ? self.loadingBar.bounds.width : self.view.bounds.width * 0.55
            self.loadingFillWidth.constant = totalWidth
            // Update gradient frame after layout
            if let grad = self.loadingFill.layer.sublayers?.first as? CAGradientLayer {
                grad.frame = CGRect(x: 0, y: 0, width: totalWidth, height: 6)
            }
            UIView.animate(withDuration: 1.2, delay: 0, options: .curveEaseInOut) {
                self.view.layoutIfNeeded()
            } completion: { _ in
                self.glowRingView.startPulseAnimation(scale: 1.06, duration: 1.2)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    self.transitionToHome()
                }
            }
        }
    }

    private func transitionToHome() {
        let home = HomeViewController()
        let nav = UINavigationController(rootViewController: home)
        nav.navigationBar.isHidden = true
        nav.modalTransitionStyle = .crossDissolve
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true)
    }
}
