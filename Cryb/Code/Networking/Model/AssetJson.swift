//
//  AttachmentModelJson.swift
//  Cryb
//
//  Created by Yagnik Suthar on 16/02/22.
//

import Foundation

// swiftlint:disable identifier_name
struct AssetJson: Decodable {
	let id: String
	let image: ImageJSON?
	let orientation: String?
	let dimensions: DimensionsJSON?
}

extension AssetJson {
	var asModel: Asset {
		Asset(id: id, image: image?.asModel, orientation: orientation, dimensions: dimensions?.asModel)
	}
}

struct ImageJSON: Decodable {
	let small: String?
	let original: String?
	let medium: String?
	let fullSize: String?
}

extension ImageJSON {
	var asModel: CrybImage {
		return CrybImage(small: small, original: original, medium: medium, fullSize: fullSize)
	}
}

struct DimensionsJSON: Decodable {
	let height: Int?
	let width: Int?
}

extension DimensionsJSON {
	var asModel: Dimensions {
		return Dimensions(height: height, width: width)
	}
}

// swiftlint:enable identifier_name
