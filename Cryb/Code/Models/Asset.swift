//
//  AttachmentModel.swift
//  Cryb
//
//  Created by Yagnik Suthar on 14/02/22.
//

import Foundation

struct Asset: Identifiable, Hashable {
	let id: String
	let image: CrybImage?
	let orientation: String?
	let dimensions: Dimensions?

	init(id: String = "", image: CrybImage? = nil, orientation: String? = "", dimensions: Dimensions? = nil) {
		self.id = id
		self.image = image
		self.orientation = orientation
		self.dimensions = dimensions
	}
}

struct Dimensions: Equatable, Hashable {
	let height: Int?
	let width: Int?
}

struct CrybImage: Equatable, Hashable {
	let small: String?
	let original: String?
	let medium: String?
	let fullSize: String?

	static func == (lhs: CrybImage, rhs: CrybImage) -> Bool {
		return lhs.small == rhs.small || lhs.original == rhs.original || lhs.medium == rhs.original || lhs.fullSize == rhs.fullSize
	}
}
