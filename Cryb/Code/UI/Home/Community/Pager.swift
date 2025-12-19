//
//  Pager.swift
//  Cryb
//
//  Created by Sacha on 24/02/2022.
//

import SwiftUI

struct Pager: View {
	let pages: [PagerPage]
	@State private var selectedPage = 0

	init<Views>(@ViewBuilder content: @escaping () -> TupleView<Views>) {
		pages = content().getViews
	}

	var body: some View {
		VStack(spacing: 0) {
			menu
			content
		}
		.background(Color.white)
	}

	private var menu: some View {
		VStack(spacing: 0) {
			HStack(spacing: 0) {
				ForEach(pages.indices, id: \.self) { index in
					Button(action: {
						withAnimation {
							selectedPage = index
						}
					}, label: {
						Text(pages[index].title)
							.foregroundColor(Color.black)
							.font(
								index == selectedPage
									? R.font.karlaBold(size: 14)?.asFont
									: R.font.karlaRegular(size: 14)?.asFont
							)
							.opacity(index == selectedPage ? 1 : 0.4)
							.frame(maxWidth: .infinity)
							.padding()
							.animation(nil)
					})
				}
			}
			ZStack(alignment: .topLeading) {
				Rectangle()
					.fill(.black.opacity(0.05))
					.frame(height: 2)
				GeometryReader { proxy in
					selector(menuWidth: proxy.size.width)
						.padding(.leading, selectorLeadingPadding(proxy: proxy))
				}
				.frame(maxHeight: 3)
			}
		}.background(Color.white)
	}

	private var content: some View {
		TabView(selection: $selectedPage) {
			ForEach(pages.indices, id: \.self) { index in
				pages[index].view
					.tag(index)
			}
		}.tabViewStyle(.page(indexDisplayMode: PageTabViewStyle.IndexDisplayMode.never))
	}

	private func selectorLeadingPadding(proxy: GeometryProxy) -> Double {
		let menuWidth = proxy.size.width
		let menuItemWidth = menuWidth / CGFloat(pages.count)
		let selectorWidth = menuItemWidth * selectorWidthMultiplier
		return menuItemWidth * CGFloat(selectedPage) + ((menuItemWidth - selectorWidth) / 2)
	}

	private let selectorWidthMultiplier = 0.54

	private func selector(menuWidth: CGFloat) -> some View {
		RoundedRectangle(cornerRadius: 1.5)
			.fill(
				LinearGradient(
					gradient:
					Gradient(colors: [
						R.color.topBlueGradient.color,
						R.color.bottomBlueGradient.color
					]),
					startPoint: .bottomLeading,
					endPoint: .topTrailing
				)
			)
			.frame(width: selectorWidthMultiplier * (menuWidth / CGFloat(pages.count)), height: 3)
	}
}

struct PagerPage: View {
	let title: String
	let view: AnyView

	var body: some View {
		view
	}
}

extension TupleView {
	var getViews: [PagerPage] {
		makeArray(from: value)
	}

	private func makeArray<Tuple>(from tuple: Tuple) -> [PagerPage] {
		func convert(child: Mirror.Child) -> PagerPage? {
			withUnsafeBytes(of: child.value) { ptr -> PagerPage? in
				let binded = ptr.bindMemory(to: PagerPage.self)
				return binded.first
			}
		}

		let tupleMirror = Mirror(reflecting: tuple)
		return tupleMirror.children.compactMap(convert)
	}
}

struct Pager_Previews: PreviewProvider {
	static var previews: some View {
		Pager {
			PagerPage(title: "Channels", view: AnyView(Text("Channels")))
			PagerPage(title: "Key Info", view: AnyView(Text("Key Info")))
			PagerPage(title: "Preferences", view: AnyView(Text("Preferences")))
		}
	}
}
