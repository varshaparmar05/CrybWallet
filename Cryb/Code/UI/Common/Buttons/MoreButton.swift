//
//  MoreButton.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 17/02/2022.
//

import SwiftUI

struct MoreButton: View {
	var color: Color = R.color.black.color
	private var dotSize: CGFloat = 3

	var body: some View {
		HStack(spacing: 4) {
			Circle()
				.fill(color)
				.frame(width: dotSize, height: dotSize)
			Circle()
				.fill(color)
				.frame(width: dotSize, height: dotSize)
			Circle()
				.fill(color)
				.frame(width: dotSize, height: dotSize)
		}
	}
}

struct MoreButton_Previews: PreviewProvider {
	static var previews: some View {
		MoreButton()
			.background(Color.red)
	}
}



struct PrivateButton: View {
    var color: Color = R.color.black.color
    private var dotSize: CGFloat = 3

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: dotSize, height: dotSize)
            Circle()
                .fill(color)
                .frame(width: dotSize, height: dotSize)
            Circle()
                .fill(color)
                .frame(width: dotSize, height: dotSize)
        }
    }
}

struct PrivateButton_Previews: PreviewProvider {
    static var previews: some View {
        MoreButton()
            .background(Color.red)
    }
}
