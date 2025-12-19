//
//  ImageView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 23/02/2022.
//

import Kingfisher
import SwiftUI

struct ImageView: View {
	let imageURL: String?
	private let size: CGSize?
	private let shouldDisplayLoader: Bool
	private let shouldDisplayProgress: Bool

	init(imageURL: String?, size: CGSize? = nil, withLoader: Bool = false, withProgress: Bool = true) {
		self.imageURL = imageURL
		self.size = size
		shouldDisplayLoader = withLoader
		shouldDisplayProgress = withProgress
	}

	var body: some View {
		GeometryReader { geometry in
			KFImage(URL(string: imageURL ?? ""))
				.placeholder { progress in
					placeholderContent(progress: progress, geometry: geometry)
				}
				.fade(duration: 0.25)
				.resizable()
				.aspectRatio(contentMode: .fill)
		}
	}

	@ViewBuilder
	func placeholderContent(progress: Progress, geometry: GeometryProxy) -> some View {
		ZStack {
			Rectangle()
				.fill(Color.clear)
				.frame(width: geometry.size.width, height: geometry.size.height)

			if shouldDisplayLoader {
				ActivityIndicator(isAnimating: .constant(true), style: .medium, color: UIColor.white)

				if shouldDisplayProgress {
					PieProgress(progress: progress.fractionCompleted)
				}
			}
		}
	}
}

struct PieProgress: View {
	let progress: Double

	var body: some View {
		Circle()
			.foregroundColor(Color.gray)
			.clipShape(PieShape(progress: progress), style: FillStyle(antialiased: true))
			.frame(width: 21, height: 21, alignment: .center)
			.animation(Animation.linear, value: progress)
	}
}

struct PieShape: Shape {
	var progress: Double = 0.0

	var animatableData: Double {
		get {
			progress
		}
		set {
			progress = newValue
		}
	}

	private let startAngle: Double = (Double.pi) * 1.5
	private var endAngle: Double { startAngle + Double.pi * 2 * progress }

	func path(in rect: CGRect) -> Path {
		var path = Path()
		let arcCenter = CGPoint(x: rect.size.width / 2, y: rect.size.width / 2)
		let radius = rect.size.width / 2
		path.move(to: arcCenter)
		path.addArc(center: arcCenter, radius: radius, startAngle: Angle(radians: startAngle), endAngle: Angle(radians: endAngle), clockwise: false)
		path.closeSubpath()
		return path
	}
}
