//
//  SplashScreen.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 28/02/2022.
//

import SwiftUI

struct SplashScreen: View {
	var body: some View {
		GeometryReader { geo in
			ZStack {
				R.image.appLogo.image
			}
			.frame(width: geo.size.width, height: geo.size.height)
		}
		.background(R.image.backgroundGradient.image
			.resizable()
			.scaledToFit()
		)
		.ignoresSafeArea()
	}
}

struct SplashScreen_Previews: PreviewProvider {
	static var previews: some View {
		SplashScreen()
	}
}
