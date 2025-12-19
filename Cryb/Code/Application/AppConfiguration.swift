//
//  AppConfiguration.swift
//  Cryb
//
//  Created by Yagnik Suthar on 04/02/22.
//

import Foundation

protocol AppConfiguration {
	var crybAuthToken: String? { get }
	var appCenterSecret: String { get }
	var crybBackendConfiguration: BackendConfiguration { get }
}

struct CrybAppConfiguration: AppConfiguration {
	let crybAuthToken: String? = nil
	var crybBackendConfiguration: BackendConfiguration
	init() {
		crybBackendConfiguration = .crybDevelop
#if DEBUG
		crybBackendConfiguration = .crybDevelop
#elseif DEMO
		crybBackendConfiguration = .crybDemo
#elseif RELEASE
		crybBackendConfiguration = .crybRelease
#endif
	}
}

enum BackendConfiguration {
	case mock
	case crybDevelop
	case crybDemo
	case crybRelease

	var apiBaseURL: URL {
		switch self {
		case .crybDevelop:
//			return URL(string: "https://api.dev.cryb.buildwith.studio/api")!
            return URL(string: "https://api-cryb-be-dev.devtomaster.com/api")!
		case .crybDemo:
			return URL(string: "https://api.demo.cryb.buildwith.studio/api")!
		case .crybRelease:
			return URL(string: "https://api.cryb.com/api")!
		case .mock:
			fatalError()
		}
	}
}

extension AppConfiguration {
	var appCenterSecret: String { "61c1ee3a-a97b-4013-abaa-fe662e057103" }
    var appGiphyAPIKey : String { "9hFrdYeEdAOadKd0oBva04s3L8w1w9bo" }
}
