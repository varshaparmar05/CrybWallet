//
//  Declarations.swift
//  Cryb
//
//  Created by Yagnik Suthar on 03/02/22.
//

import Foundation
import SwiftUI
import UIKit

// MARK: - typealiases

// MARK: - R.swift typealias

// typealias AppStrings = R.string
typealias AppImages = R.image
typealias AppColors = R.color
typealias AppFonts = R.font
// typealias AppNib = R.nib

let mainScreenBounds = UIScreen.main.bounds.size

let linearGradientColor = LinearGradient(colors: [Color(AppColors.topBlueGredient() ?? .red), Color(AppColors.bottomBlueGredient() ?? .black)], startPoint: .top, endPoint: .bottom)
let gradientColor = [Color(AppColors.topBlueGredient() ?? .red), Color(AppColors.bottomBlueGredient() ?? .black)]
let gredientColorsWithAlpha = [Color(AppColors.topBlueGredient() ?? .red).opacity(0.1), Color(AppColors.bottomBlueGredient() ?? .black).opacity(0.1)]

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
