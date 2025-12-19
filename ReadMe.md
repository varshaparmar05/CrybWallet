# Cryb

---

# Overview

Cryb is a social crypto currency application. Cryb is your one stop crypto application for research, and educational needs. Cryb offers a unique social media experience with social applications to help users connect in a safe and secure manner. Cryb's application helps users understand the blockchain with resources for every type level of investor.

# Docs

[JIRA](https://pbj.atlassian.net/jira/software/projects/CRYB/boards/19)

[Figma](https://www.figma.com/file/iK3UqD8meUY9Wr9TAx9OGy/Cryb---Design?node-id=550%3A16053)

[API](https://api.dev.cryb.buildwith.studio/docs/)

# App Structure

The main structure of the app contains three folders : 
* **Resources**: it contains all the assets, fonts, images, lottie animations and icons. This folder is maintly use to all any resources useful for the project.
* **Configuration**: it contains all the configuration files : info.plist, firebase config files, storekit test files..etc
* **Code**: it contains all the code of the app : **Networking** has all the network layer implementation and json models. **Extensions** has all the extensions, general classes that are used accross the project. **UI** has all the ui for the app, all the views and viewmodels that are grouped into folders that match the general UI architecture of the app (Onboarding, Home..etc.). **Stores** contains the singleton classes to store data at runtime. Models contains all the models used in the app. **Tracking** contains the firebase event tracking. 

## Flows

The app contains multiple flows and sub-flows such as onboarding, Home, community admin settings ect... 
Each of the flows is represented in the app as a root SwiftUI view. This root view takes care of handling the navigation. 
Each view of the flow, when needed, will send a callback to the root view which will navigate to the next view.
This has the benefit of handling the navigation elegantly in pure swift. All the required dependencies are simply passed to the flow. 

### Flow classes

* AdminFlow
* ChannelsSettingsFlow
* AdminRoleFlow
* AdminInfoFlow
* SignUpFlow
* HomeFlow

## Stores

In order to have one source of truth, store classes such as AppStore, UserStore and CommunityStore are used as singletons created at the very top of the view tree. These stores are then passed down to the subviews. Stores will handle all the API calls and keep a state of the already fetched data. 
Most of the time, Viewmodels will call the api through a store instead of the repository directly. They can use a callback in the function to handle the result or subscribe to the changes of the store. Any viewmodel subscribing to the store will be aware of the changes and update the UI accordingly. This means that viewmodels won't have to reload data all the time if it's not needed. 
Calls are also handled in one place, this is very useful especially for the all the calls related to the user wich affect the entirety of the app.

# Contribution

### Libraries 

We use several SDKs :

* [AppCenter](https://github.com/microsoft/appcenter-sdk-apple): App Center is your continuous integration, delivery and learning solution for iOS.

* [Networking](https://github.com/freshOS/Networking) - Networking brings together URLSession, Combine, Decodable and Generics to make connecting to a JSON api a breeze.

* [Firebase](https://github.com/firebase/firebase-ios-sdk): Firebase is an app development platform with tools to help you build, grow and monetize your app.

* [Branch](https://github.com/BranchMetrics/ios-branch-sdk-spm): The industry-leading mobile measurement and deep linking platform.

* [PartialSheet](https://github.com/AndreaMiotto/PartialSheet): A custom SwiftUI modifier to present a Partial Modal Sheet based on his content size.

* [Kingfisher](https://github.com/onevcat/Kingfisher): Kingfisher is a powerful, pure-Swift library for downloading and caching images from the web. It provides you a chance to use a pure-Swift way to work with remote images in your app.

* [R.swift](https://github.com/mac-cain13/R.swift.Library): Get strong typed, autocompleted resources like images, fonts and segues in Swift projects

* [CardCarousel](https://github.com/Pafgz/CardCarousel): Card carousel is an elegant SwiftUI slider compatible with Swift Package Manager

* [PopupView](https://github.com/exyte/PopupView): Toasts, alerts and popups library written with SwiftUI

* [StreamChatSwiftUI](https://github.com/GetStream/stream-chat-swiftui): StreamChatSwiftUI provides local database logic and API calls, provided by the StreamChat dependency, as well as UIKit components.

* [Introspec](https://github.com/siteline/SwiftUI-Introspect): Introspect allows you to get the underlying UIKit or AppKit element of a SwiftUI view.


### Guidelines
This app is built using **MVVM**, with the help **Combine** and **Swiftui**. The assets are managed by **R.swift**. **SwiftLint** is runing at each build to improve consistency in term of style and Swiftformat is running each time the test target is build.

# Tools

The app is built with Xcode 13, Swift 5 and Swiftui

## SwiftLint
A tool to enforce Swift style and conventions
### Set up
Install [SwiftLint](https://github.com/realm/SwiftLint) on your machine 
```
brew install swiftlint
```

## SwiftFormat
SwiftFormat is a code library and command-line tool for reformatting Swift code on macOS or Linux.
### Setup
Install [SwiftFormat](https://github.com/nicklockwood/SwiftFormat)
```
brew install swiftformat
```
### Run
Run SwiftFormat while running target CrybTests with Cmd+Shift+U
