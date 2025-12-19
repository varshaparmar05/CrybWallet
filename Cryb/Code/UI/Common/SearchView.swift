//
//  SearchView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 16/03/2022.
//

import SwiftUI

struct SearchView: View {
	@Binding private var searchText: String
	private let placeholder: String
	private let isEnabled: Bool

	init(_ searchText: Binding<String>, placeholder: String, isEnabled: Bool = true) {
		_searchText = searchText
		self.placeholder = placeholder
		self.isEnabled = isEnabled
	}

	var body: some View {
		ZStack(alignment: .trailing) {
			TextField(placeholder, text: $searchText)
				.frame(height: 46)
				.padding(.trailing, 21)
				.disabled(!isEnabled)

			R.image.search.image
				.frame(alignment: .trailing)
		}
		.padding(.horizontal, 18)
		.background(R.color.lightGrayTransparent.color)
		.clipShape(Capsule())
		.padding(.horizontal, 18)
		.padding(.top, 31)
		.padding(.bottom, 7)
	}
}

struct SearchView_Previews: PreviewProvider {
	static var previews: some View {
		VStack {
			SearchView(.constant(""), placeholder: "Add Members to this Role")
			SearchView(.constant("George"), placeholder: "Add Members to this Role")
			SearchView(.constant("George"), placeholder: "Add Members to this Role", isEnabled: false)
		}
	}
}
