//
//  SwiftLoader.swift
//  Reltime
//
//  Created by Abhijith on 22/01/22.
//

//
//  SwiftLoader.swift
//

import Foundation
import UIKit
import QuartzCore
import CoreGraphics
import Alamofire

let loaderSpinnerMarginSide: CGFloat = 35.0
let loaderSpinnerMarginTop: CGFloat = 20.0
let loaderTitleMargin: CGFloat = 5.0

public class SwiftLoader: UIView {

    // MARK: - Declarations

    var coverView: UIView?
    var titleLabel: UILabel?
    var loadingView: SwiftLoadingView?
    var animated: Bool = true
    var canUpdated = false
    var title: String?

    // MARK: - General configuration and intializations

    var config: Config = Config() {
        didSet {
            self.loadingView?.config = config
        }
    }

    override public var frame: CGRect {
        didSet {
            self.update()
        }
    }

    class var sharedInstance: SwiftLoader {
        struct Singleton {
            static let instance = SwiftLoader(frame: CGRect(x: 0, y: 0, width: Config().size, height: Config().size))

        }
        return Singleton.instance
    }

    // MARK: - Show loader functions

    public class func show(animated: Bool = true,vc: UIViewController) {
        if (NetworkReachabilityManager()!.isReachable) {
            self.show(title: nil, animated: animated, vc: vc)
        } else {
         //   let currentWindow: UIWindow = A!
          
            vc.showToast(toastMessage: "Check your network connectivity.",3)
        }
    }

    public class func show(title: String?, animated: Bool,vc: UIViewController) {
        DispatchQueue.main.async {
    //let currentWindow: UIWindow = AppDelegate.shared().window!
            
            let loader = SwiftLoader.sharedInstance
            loader.canUpdated = true
            loader.animated = animated
            loader.title = title
            loader.update()
            
            let height: CGFloat = UIScreen.main.bounds.size.height
            let width: CGFloat = UIScreen.main.bounds.size.width
            let center: CGPoint = CGPoint(x: width / 2.0, y: height / 2.0)
            
            loader.center = center
            
            if loader.superview == nil {
                loader.coverView = UIView(frame: vc.view.bounds)
                loader.coverView?.backgroundColor = loader.config.foregroundColor.withAlphaComponent(loader.config.foregroundAlpha)
                vc.view.addSubview(loader.coverView!)
                vc.view.addSubview(loader)
                loader.start()
            }
        }
    }

    // MARK: - Hide loader functions

    public class func hide() {
        let loader = SwiftLoader.sharedInstance
        loader.stop()
    }

    // MARK: - General config, start, stop and update functions

    public class func setConfig(config: Config) {
        let loader = SwiftLoader.sharedInstance
        loader.config = config
        loader.frame =
            CGRect(x: 0, y: 0, width: loader.config.size, height: loader.config.size)
    }

    /**
     Private methods
     */

    func setup() {
        self.alpha = 0
        self.update()
    }

    func start() {
        self.loadingView?.start()

        if self.animated {
            UIView.animate(withDuration: 0.3, animations: { () -> Void in
                self.alpha = 1
            }, completion: { (_) -> Void in

            })
        } else {
            self.alpha = 1
        }
    }

    func stop() {

        if self.animated {
            UIView.animate(withDuration: 0.3, animations: { () -> Void in
                self.alpha = 0
            }, completion: { (_) -> Void in
                self.removeFromSuperview()
                self.coverView?.removeFromSuperview()
                self.loadingView?.stop()
            })
        } else {
            self.alpha = 0
            self.removeFromSuperview()
            self.coverView?.removeFromSuperview()
            self.loadingView?.stop()
        }
    }

    private func update() {
        self.backgroundColor = self.config.backgroundColor
        self.layer.cornerRadius = self.config.cornerRadius
        let loadingViewSize = self.frame.size.width - (loaderSpinnerMarginSide * 2)

        if self.loadingView == nil {
            self.loadingView = SwiftLoadingView(frame: self.frameForSpinner())
            self.addSubview(self.loadingView!)
        } else {
            self.loadingView?.frame = self.frameForSpinner()
        }

        if self.titleLabel == nil {
            self.titleLabel = UILabel(frame: CGRect(x: loaderTitleMargin, y: loaderSpinnerMarginTop + loadingViewSize, width: self.frame.width - loaderTitleMargin*2, height: 42.0))
            self.addSubview(self.titleLabel!)
            self.titleLabel?.numberOfLines = 1
            self.titleLabel?.textAlignment = NSTextAlignment.center
            self.titleLabel?.adjustsFontSizeToFitWidth = true
        } else {
            self.titleLabel?.frame = CGRect(x: loaderTitleMargin, y: loaderSpinnerMarginTop + loadingViewSize, width: self.frame.width - loaderTitleMargin*2, height: 42.0)

        }

        self.titleLabel?.font = self.config.titleTextFont
        self.titleLabel?.textColor = self.config.titleTextColor
        self.titleLabel?.text = self.title

        self.titleLabel?.isHidden = self.title == nil
    }

    // MARK: - Frame for spinner

    func frameForSpinner() -> CGRect {
        let loadingViewSize = self.frame.size.width - (loaderSpinnerMarginSide * 2)

        if self.title == nil {
            let yOffset = (self.frame.size.height - loadingViewSize) / 2

            return CGRect(x: loaderSpinnerMarginSide, y: yOffset, width: loadingViewSize, height: loadingViewSize)
        }
        return CGRect(x: loaderSpinnerMarginSide, y: loaderSpinnerMarginTop, width: loadingViewSize, height: loadingViewSize)
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        self.setup()
    }

    required public init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }

    // MARK: - Loader view

    class SwiftLoadingView: UIView {

        private var lineWidth: Float?
        private var lineTintColor: UIColor?
        private var backgroundLayer: CAShapeLayer?
        private var isSpinning: Bool?

        var config: Config = Config() {
            didSet {
                self.update()
            }
        }

        override init(frame: CGRect) {
            super.init(frame: frame)
            self.setup()
        }

        required init?(coder aDecoder: NSCoder) {
            super.init(coder: aDecoder)
        }

        // MARK: - Setup loader view

        func setup() {
            self.backgroundColor = UIColor.clear
            self.lineWidth = fmaxf(Float(self.frame.size.width) * 0.025, config.spinnerLineWidth)

            self.backgroundLayer = CAShapeLayer()
            self.backgroundLayer?.strokeColor = self.config.spinnerColor.cgColor
            self.backgroundLayer?.fillColor = self.backgroundColor?.cgColor
            self.backgroundLayer?.lineCap = .round
            self.backgroundLayer?.lineWidth = CGFloat(self.lineWidth!)
            self.layer.addSublayer(self.backgroundLayer!)
        }

        private func update() {
            self.lineWidth = self.config.spinnerLineWidth

            self.backgroundLayer?.lineWidth = CGFloat(self.lineWidth!)
            self.backgroundLayer?.strokeColor = self.config.spinnerColor.cgColor
        }

        // MARK: - Draw circle

        override func draw(_ rect: CGRect) {
            self.backgroundLayer?.frame = self.bounds
        }

        private func drawBackgroundCircle(partial: Bool) {
            let startAngle: CGFloat = CGFloat(Double.pi) / CGFloat(2.0)
            var endAngle: CGFloat = (2.0 * CGFloat(Double.pi)) + startAngle

            let center: CGPoint = CGPoint(x: self.bounds.size.width / 2, y: self.bounds.size.height / 2)
            let radius: CGFloat = (CGFloat(self.bounds.size.width) - CGFloat(self.lineWidth!)) / CGFloat(2.0)

            let processBackgroundPath: UIBezierPath = UIBezierPath()
            processBackgroundPath.lineWidth = CGFloat(self.lineWidth!)

            if partial {
                endAngle = (1.8 * CGFloat(Double.pi)) + startAngle
            }

            processBackgroundPath.addArc(withCenter: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: true)
            self.backgroundLayer?.path = processBackgroundPath.cgPath
        }

        // MARK: - Start and Stop spinning

        func start() {
            self.isSpinning? = true
            self.drawBackgroundCircle(partial: true)

            let rotationAnimation: CABasicAnimation = CABasicAnimation(keyPath: "transform.rotation.z")
            rotationAnimation.toValue = NSNumber(value: Double.pi * 2.0)
            rotationAnimation.duration = 1
            rotationAnimation.isCumulative = true
            rotationAnimation.repeatCount = HUGE
            self.backgroundLayer?.add(rotationAnimation, forKey: "rotationAnimation")
        }

        func stop() {
            self.drawBackgroundCircle(partial: false)

            self.backgroundLayer?.removeAllAnimations()
            self.isSpinning? = false
        }
    }

    // MARK: - Loader configuration

    public struct Config {

        /**
         *  Size of loader
         */
        public var size: CGFloat = 120.0

        /**
         *  Color of spinner view
         */
        public var spinnerColor = UIColor.systemBlue
        /**
         *  S
         */
        public var spinnerLineWidth: Float = 2.0

        /**
         *  Color of title text
         */
        public var titleTextColor = UIColor.black

        /**
         *  Font for title text in loader
         */
        public var titleTextFont: UIFont = UIFont.systemFont(ofSize: 13)

        /**
         *  Background color for loader
         */
        public var backgroundColor = UIColor.clear

        /**
         *  Foreground color
         */
        public var foregroundColor = UIColor.black

        /**
         *  Foreground alpha CGFloat, between 0.0 and 1.0
         */
        public var foregroundAlpha: CGFloat = 0.3

        /**
         *  Corner radius for loader
         */
        public var cornerRadius: CGFloat = 10.0

        public init() {}

    }
}
