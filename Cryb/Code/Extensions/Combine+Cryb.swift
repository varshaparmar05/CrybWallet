//
//  Combine+Cryb.swift
//  Cryb
//
//  Created by Yagnik Suthar on 10/02/22.
//

import Combine
import Foundation
import UIKit

extension Publisher {
	func ignoreError() -> AnyPublisher<Output, Never> {
		self.catch { _ in Empty() }.eraseToAnyPublisher()
	}

	func sink(receiveValue: @escaping ((Self.Output) -> Void)) -> AnyCancellable {
		sink(receiveCompletion: { _ in }, receiveValue: receiveValue)
	}

	func sink(receiveCompletion completion: @escaping ((Subscribers.Completion<Self.Failure>) -> Void)) -> AnyCancellable {
		sink(receiveCompletion: completion, receiveValue: { _ in })
	}

	func sink(receiveCompletion completion: (() -> Void)?) -> AnyCancellable {
		sink(receiveCompletion: { _ in completion?() }, receiveValue: { _ in })
	}

	func optional() -> AnyPublisher<Output?, Failure> {
		map { Optional($0) }.eraseToAnyPublisher()
	}

	func asVoid() -> AnyPublisher<Void, Failure> {
		map { _ in () }.eraseToAnyPublisher()
	}

	func lazyRetryWithDelay<S, NewPublisher: Publisher>(
		catchHandler: @escaping (Error) -> NewPublisher,
		retries: Int,
		delay: S.SchedulerTimeType.Stride,
		scheduler: S
	) -> AnyPublisher<Output, Failure>
		where S: Scheduler, NewPublisher.Output == Output, NewPublisher.Failure == Failure {
		delayIfFailure(for: delay, scheduler: scheduler)
			.catch(catchHandler)
			.retry(retries)
			.eraseToAnyPublisher()
	}

	func retryWithDelay<S>(
		retries: Int,
		delay: S.SchedulerTimeType.Stride,
		scheduler: S
	) -> AnyPublisher<Output, Failure> where S: Scheduler {
		delayIfFailure(for: delay, scheduler: scheduler)
			.retry(retries)
			.eraseToAnyPublisher()
	}

	private func delayIfFailure<S>(
		for delay: S.SchedulerTimeType.Stride,
		scheduler: S
	) -> AnyPublisher<Output, Failure> where S: Scheduler {
		self.catch { error in
			Future { completion in
				scheduler.schedule(after: scheduler.now.advanced(by: delay)) {
					completion(.failure(error))
				}
			}
		}
		.eraseToAnyPublisher()
	}

	func onSuccess<T>(_ block: @escaping (Output) -> T) -> AnyPublisher<T, Failure> {
		map(block).eraseToAnyPublisher()
	}

	func onSuccess<T>(_ block: @escaping (Output) -> AnyPublisher<T, Failure>) -> AnyPublisher<T, Failure> {
		flatMap { output -> AnyPublisher<T, Failure> in
			block(output)
		}.eraseToAnyPublisher()
	}

	func onSuccess<T>(_ publisher: AnyPublisher<T, Failure>) -> AnyPublisher<T, Failure> {
		flatMap { _ -> AnyPublisher<T, Failure> in
			publisher
		}.eraseToAnyPublisher()
	}

	func onSuccessComplete<T>(_ block: @escaping (Output) -> T) -> AnyCancellable {
		map(block)
			.eraseToAnyPublisher()
			.sink()
	}

	func onSuccessComplete<T>(_ block: @escaping (Output) -> AnyPublisher<T, Failure>) -> AnyCancellable {
		flatMap { output -> AnyPublisher<T, Failure> in
			block(output)
		}
		.eraseToAnyPublisher()
		.sink()
	}

	func onSuccessComplete<T>(_ publisher: AnyPublisher<T, Failure>) -> AnyCancellable {
		flatMap { _ -> AnyPublisher<T, Failure> in
			publisher
		}
		.eraseToAnyPublisher()
		.sink()
	}

	func onError(_ block: @escaping (Failure) -> Void) -> AnyPublisher<Output, Failure> {
		mapError { error -> Failure in
			block(error)
			return error
		}
		.eraseToAnyPublisher()
	}

	func onResult(_ block: @escaping () -> Void) -> AnyPublisher<Output, Failure> {
		map { o -> Output in
			block()
			return o
		}.mapError { e -> Failure in
			block()
			return e
		}.eraseToAnyPublisher()
	}

	func onComplete(_ block: @escaping () -> Void) -> AnyCancellable {
		sink(receiveCompletion: { _ in
			block()
		}, receiveValue: { _ in })
	}

	func sink() -> AnyCancellable {
		sink(receiveCompletion: { _ in }, receiveValue: { _ in })
	}
}

extension Publisher where Failure == Never {
	func assign<Object: AnyObject>(to keyPath: ReferenceWritableKeyPath<Object, Output>, withoutRetaining object: Object) -> AnyCancellable {
		sink { [weak object] in
			object?[keyPath: keyPath] = $0
		}
	}
}
