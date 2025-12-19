//
//  Transition.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 24/02/2022.
//

import SwiftUI

extension AnyTransition {
	static var fade: AnyTransition {
		AnyTransition.opacity.animation(.easeInOut(duration: 0.2))
	}
}
