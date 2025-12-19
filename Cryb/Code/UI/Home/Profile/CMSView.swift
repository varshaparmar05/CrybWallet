//
//  CMSView.swift
//  Cryb
//
//  Created by Yagnik Suthar on 18/02/22.
//

import Foundation

import SwiftUI
import WebKit

struct CMSView: UIViewRepresentable {
	var url: URL

	func makeUIView(context: Context) -> WKWebView {
		return WKWebView()
	}

	func updateUIView(_ webView: WKWebView, context: Context) {
		let request = URLRequest(url: url)
		webView.load(request)
	}
}
