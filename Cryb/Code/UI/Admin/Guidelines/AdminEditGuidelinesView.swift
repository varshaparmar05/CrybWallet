//
//  GuidelinesSettingView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 18/02/2022.
//

import SwiftUI

struct AdminEditGuidelinesView: View {
	@Environment(\.presentationMode) private var presentationMode
	@StateObject private var viewModel: AdminGuidelinesViewModel

	init(community: Community, store: CommunityStore) {
		_viewModel = StateObject(wrappedValue: AdminGuidelinesViewModel(community: community, communityStore: store))
	}

	var body: some View {
		AdminEditGuidelinesContentView(guidelines: $viewModel.textManager.nsString, range: $viewModel.textManager.range, onTapSaveGuidelines: {
			viewModel.saveGuidelines {
				close()
			}
		}, onTapStyle: viewModel.changeStyle, onTapBack: close)
	}

	private func close() {
		presentationMode.wrappedValue.dismiss()
	}
}

struct AdminEditGuidelinesContentView: View {
	@State private var showStyleView: Bool = false

	@Binding var guidelines: NSAttributedString
	@Binding var range: NSRange
	let onTapSaveGuidelines: () -> Void
	let onTapStyle: (TextStyleType) -> Void
	let onTapBack: () -> Void

	var body: some View {
		VStack {
			RichTextEditor(text: $guidelines, range: $range)

			footer
		}
		.navigationBarBackButtonHidden(true)
		.navigationBarTitleDisplayMode(.inline)
		.toolbar {
			ToolbarItemGroup(placement: .navigationBarLeading) {
				Button(action: {
					withAnimation {
						onTapBack()
					}
				}, label: {
					R.image.backArrow.image
				})
				StyledText("Guidelines", font: UIFont.appFont(size: 16, weight: .bold), color: R.color.lightBlack.color)
			}
		}
	}

	private var footer: some View {
		ZStack(alignment: .leading) {
			HStack(spacing: 0) {
				Button(action: {
					showStyleView.toggle()
				}, label: {
					R.image.style.image
				})

				LargeCapsuleButton("Save Guidelines", style: .gradient, action: {
					onTapSaveGuidelines()
				})
				.padding(.leading, 7)
			}

			if showStyleView {
				TextStyleView(onTapStyle: onTapStyle)
					.offset(y: -60)
			}
		}
		.padding(.horizontal, 20)
		.padding(.bottom, 10)
	}
}

struct AdminEditGuidelinesContentView_Previews: PreviewProvider {
	static var previews: some View {
		AdminEditGuidelinesContentView(guidelines: .constant(NSAttributedString(string: "Text for the guidelines")), range: .constant(NSRange(location: 0, length: 0)), onTapSaveGuidelines: {}, onTapStyle: { _ in }, onTapBack: {})
	}
}
