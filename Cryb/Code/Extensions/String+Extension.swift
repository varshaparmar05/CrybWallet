//
//  String+Extension.swift
//  Cryb
//
//  Created by Yagnik Suthar on 04/02/22.
//

import Foundation

extension String {
	var isValidEmail: Bool {
		// swiftlint:disable line_length
		let emailFormat = "(?:[\\p{L}0-9!#$%\\&'*+/=?\\^_`{|}~-]+(?:\\.[\\p{L}0-9!#$%\\&'*+/=?\\^_`{|}" + "~-]+)*|\"(?:[\\x01-\\x08\\x0b\\x0c\\x0e-\\x1f\\x21\\x23-\\x5b\\x5d-\\" + "x7f]|\\\\[\\x01-\\x09\\x0b\\x0c\\x0e-\\x7f])*\")@(?:(?:[\\p{L}0-9](?:[a-" + "z0-9-]*[\\p{L}0-9])?\\.)+[\\p{L}0-9](?:[\\p{L}0-9-]*[\\p{L}0-9])?|\\[(?:(?:25[0-5" + "]|2[0-4][0-9]|[01]?[0-9][0-9]?)\\.){3}(?:25[0-5]|2[0-4][0-9]|[01]?[0-" + "9][0-9]?|[\\p{L}0-9-]*[\\p{L}0-9]:(?:[\\x01-\\x08\\x0b\\x0c\\x0e-\\x1f\\x21" + "-\\x5a\\x53-\\x7f]|\\\\[\\x01-\\x09\\x0b\\x0c\\x0e-\\x7f])+)\\])"
		let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailFormat)
		return emailPredicate.evaluate(with: self)
	}

	var initials: String {
		return replacingOccurrences(of: "@", with: "").components(separatedBy: " ")
			.reduce("") {
				($0.isEmpty ? "" : "\($0.first?.uppercased() ?? "")") +
					($1.isEmpty ? "" : "\($1.first?.uppercased() ?? "")")
			}
	}

	var asAttributedString: NSAttributedString? {
		let data = Data(utf8)
		do {
			let attributedString = try NSAttributedString(data: data, options: [.documentType: NSAttributedString.DocumentType.html], documentAttributes: nil)
			return attributedString
		} catch let error as NSError {
			Logger.error("\(error)")
			return nil
		}
	}

	func toDate() -> Date? {
		let formatter = DateFormatter()
		formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSSSSZ"
		let date = formatter.date(from: self)
		return date
	}
}

extension Optional where Wrapped == String {
	var isBlanked: Bool {
		if let string = self {
			return string.isEmpty
		} else {
			return true
		}
	}
}

extension NSAttributedString {
	var asHtml: String? {
		let documentAttributes = [NSAttributedString.DocumentAttributeKey.documentType: NSAttributedString.DocumentType.html]
		do {
			let htmlData = try data(from: NSMakeRange(0, length), documentAttributes: documentAttributes)
			if let htmlString = String(data: htmlData, encoding: String.Encoding.utf8) {
				return htmlString
			}
		} catch {
			Logger.error("error creating HTML from Attributed String")
		}
		return nil
	}
}
