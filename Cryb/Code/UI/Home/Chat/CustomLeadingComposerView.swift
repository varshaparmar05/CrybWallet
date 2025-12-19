//
//  CustomLeadingComposerView.swift
//  Cryb
//
//  Created by Sacha on 24/02/2022.
//

import StreamChatSwiftUI
import SwiftUI

struct CustomLeadingComposerView: View {
	@Binding var state: PickerTypeState

	var body: some View {
		switch state {
		case let .expanded(attachmentPickerType):
			Button(action: {
				state = PickerTypeState.expanded(AttachmentPickerType.instantCommands)
			}, label: {
				ZStack {
                    Text(verbatim: "")
                        .frame(width: 47, height: 47, alignment: .center)
                         Circle()
                            .stroke(Color.gray, lineWidth: 1)
					Image("ComposerViewPlusAdd")
						.resizable()
						.frame(width: 21, height: 21)
				}
			})
		case .collapsed:
			Button(action: {
				state = .expanded(AttachmentPickerType.none)
			}, label: {
				Image(systemName: "chevron.forward")
					.resizable()
					.scaledToFit()
					.frame(width: 20, height: 20)
					.padding(.horizontal, 2)
					.padding(.vertical, 6)
			})
		}
	}
}
