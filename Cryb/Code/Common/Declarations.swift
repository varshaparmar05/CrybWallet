//
//  Declarations.swift
//  Cryb
//
//  Created by Yagnik Suthar on 03/02/22.
//

import Foundation
import SwiftUI
import UIKit

let mainScreenBounds = UIScreen.main.bounds.size

let safeAreaInsets: UIEdgeInsets? = UIApplication.shared.windows.first?.safeAreaInsets

let gradientColor = [R.color.topBlueGradient.color, R.color.bottomBlueGradient.color]
let linearGradientColor = LinearGradient(colors: gradientColor, startPoint: .top, endPoint: .bottom)

let gradientColorsWithAlpha = [R.color.topBlueGradient.color.opacity(0.1), R.color.bottomBlueGradient.color.opacity(0.1)]
let linearGradientColorAlpha = LinearGradient(colors: gradientColorsWithAlpha, startPoint: .top, endPoint: .bottom)
let sidewayGradient = LinearGradient(colors: gradientColor, startPoint: .topLeading, endPoint: .bottomTrailing)

func convertToDictionary(text: String) -> [String: Any]? {
	if let data = text.data(using: .utf8) {
		do {
			return try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any]
		} catch {
			print(error.localizedDescription)
		}
	}
	return nil
}

func delayed(closure: @escaping () -> Void) {
	DispatchQueue.main.asyncAfter(deadline: .now() + 0.1, execute: closure)
}
