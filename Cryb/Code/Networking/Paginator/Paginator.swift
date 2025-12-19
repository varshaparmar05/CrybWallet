//
//  Paginator.swift
//
//
//  Created by Sacha on 31/07/2020.
//

import Combine
import Foundation

public protocol Paginator {
	associatedtype Model
	var objects: CurrentValueSubject<[Model], Never> { get }
	func resetPage()
	var hasNextPage: Bool { get }
	func fetchNextPage() -> AnyPublisher<[Model], Error>
	var pageSize: Int? { get set }
}
