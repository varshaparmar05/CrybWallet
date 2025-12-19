//
//  SwiftUIView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 25/03/2022.
//

import SwiftUI

struct TextStyleView: View {
	@State var showSizeList: Bool = false

	let onTapStyle: (TextStyleType) -> Void

	var body: some View {
		ZStack(alignment: .leading) {
			HStack(spacing: 20) {
				fontSize
				boldButton
				underlineButton
				strikeThroughButton
			}
			.frame(height: 50)
			.padding(.horizontal, 16)
			.background(R.color.lightGray.color)
			.clipShape(Capsule())
			.shadow(radius: 0.5)
			if showSizeList {
				ExtraStyleView {
					size
				}
				.offset(y: -48)
			}
		}
	}

	private var fontSize: some View {
		Button(action: {
			showSizeList.toggle()
		}, label: {
			HStack(spacing: 0) {
				StyledText("A", font: UIFont.appFont(size: 25))
				StyledText("A", font: UIFont.appFont(size: 17))
			}
		})
	}

	private var size: some View {
		ScrollView(.horizontal, showsIndicators: false) {
			HStack {
				ForEach(Range(10 ... 25), id: \.self) { size in
					Button(action: {
						onTapStyle(.size(CGFloat(size)))
					}, label: {
						StyledText("\(size)", font: UIFont.appFont(size: 20))
					})
					.padding(.horizontal, 4)
				}
			}
		}
		.frame(height: 40)
		.padding(.horizontal, 10)
		.background(R.color.lightGray.color)
		.clipShape(Capsule())
		.shadow(radius: 0.5)
	}

	private var boldButton: some View {
		Button(action: {
			showSizeList = false
			onTapStyle(.bold)
		}, label: {
			StyledText("B", font: UIFont.appFont(size: 25, weight: .bold))
		})
	}

	private var underlineButton: some View {
		Button(action: {
			showSizeList = false
			onTapStyle(.underline)
		}, label: {
			Text("U")
				.underline()
				.font(UIFont.appFont(size: 25).asFont)
				.foregroundColor(R.color.lightBlack.color)
		})
	}

	private var strikeThroughButton: some View {
		Button(action: {
			showSizeList = false
			onTapStyle(.strikeThrough)
		}, label: {
			Text("S")
				.strikethrough()
				.font(UIFont.appFont(size: 25).asFont)
				.foregroundColor(R.color.lightBlack.color)
		})
	}
}

struct SwiftUIView_Previews: PreviewProvider {
	static var previews: some View {
		TextStyleView(showSizeList: true) { _ in
		}
	}
}

struct ExtraStyleView<Content: View>: View {
	let content: () -> Content

	var body: some View {
		content()
	}
}
