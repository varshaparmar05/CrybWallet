//
//  String+Extension.swift
//  Cryb
//
//  Created by Yagnik Suthar on 14/02/22.
//

import SwiftUI
import UIKit

extension UIImage {
	var image: Image {
		Image(uiImage: self)
	}

	var asData: Data? { jpegData(compressionQuality: 1) }
}
