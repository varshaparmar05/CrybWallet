//
//  CloseButton.swift
//  Cryb
//
//  Created by Yagnik Suthar on 07/02/22.
//

import SwiftUI

struct ImageButton: View {
	let image: Image
	let action: () -> Void

	init(image: Image = Image(""), action: @escaping () -> Void) {
		self.image = image
		self.action = action
	}

	var body: some View {
		Button {
			action()
		} label: {
			ZStack {
				image
			}
			.clipShape(Circle())
		}
		.frame(maxWidth: .infinity)
	}
}

struct ImageButtonWithCorner: View {
    let image: Image
    let action: () -> Void

    init(image: Image = Image(""), action: @escaping () -> Void) {
        self.image = image
        self.action = action
    }

    var body: some View {
        Button {
            action()
        } label: {
            ZStack {
                image
            }
            .aspectRatio(contentMode: .fit)
            .clipped()
        }
        .frame(maxWidth: .infinity)
    }
}
