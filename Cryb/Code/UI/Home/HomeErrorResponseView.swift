//
//  HomeErrorResponse.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 28/03/2022.
//

import SwiftUI

struct HomeErrorResponseView: View {
	let retry: () -> Void

	var body: some View {
		VStack(spacing: 0) {
			R.image.errorResponse.image

			StyledText("Whoops!", font: UIFont.appFont(size: 18, weight: .bold))
				.padding(.top, 18)

			StyledText("Looks like Cryb isn’t responding.", font: UIFont.appFont(size: 13))
				.padding(.top, 2)
				.padding(.horizontal, 16)

			SmallCapsuleButton("Retry", style: .gradient, font: UIFont.appFont(size: 14, weight: .bold), width: 128, height: 40) {
				retry()
			}
			.padding(.top, 18)
		}
		.background(R.color.white.color)
	}
}

struct HomeErrorResponse_Previews: PreviewProvider {
	static var previews: some View {
		HomeErrorResponseView {}
	}
}
