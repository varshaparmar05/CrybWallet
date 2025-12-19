//
//  BurgerMenuView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 16/02/2022.
//

import SwiftUI

struct BurgerMenuView: View {
	var body: some View {
		VStack(spacing: 0) {
			buttonLine
				.padding(.bottom, 4)
			buttonLine
				.padding(.bottom, 4)
		}
	}

	var buttonLine: some View {
		Capsule()
			.frame(width: 19, height: 2)
			.foregroundColor(R.color.black.color)
	}
}

struct BurgerMenuView_Previews: PreviewProvider {
	static var previews: some View {
		BurgerMenuView()
	}
}
