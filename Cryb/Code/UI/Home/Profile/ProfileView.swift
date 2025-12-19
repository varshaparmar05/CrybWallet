//
//  ProfileView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 11/02/2022.
//

import Combine
import SwiftUI
import  UIKit
import StreamChatUI
struct ProfileView: View {
	@StateObject var viewModel: ProfileViewModel
	@Binding var showNavigationBar: Bool

	@State private var newImage: UIImage?

	@State private var showEditAvatarSheet = false
	@State private var showImagePicker = false
	@State private var showSaveAvatarSheet = false
	@State private var showMoreOptions = false
	@State private var photoSource: UIImagePickerController.SourceType = .photoLibrary
	@State private var showLogoutPopUp = false
	@State private var showCMSPage = false
	@State private var shouldNavigate: Bool = false
	@State private var updateStage: ProfileUpdateState = .displayName

	init(userStore: UserStore, communityStore: CommunityStore, showNavigationBar: Binding<Bool>) {
		_viewModel = StateObject(wrappedValue: ProfileViewModel(userStore: userStore, communityStore: communityStore))
		_showNavigationBar = showNavigationBar
	}

	var body: some View {
		NavigationView {
			VStack(spacing: 0) {
				header
				ScrollView(.vertical) {
					profileDetails
						.padding()
					userDetailsButtonList
						.padding(.top, 49)
					Spacer().frame(height: 20, alignment: .center)
					// TODO: Uncomment when feature will be implemented
//					userCommunities
				}
			}
			.navigationBarHidden(true)
		}
		.overlay(
			ZStack {
				Color.black.opacity(0.5)
				ActivityIndicator(color: .black)
			}
			.ignoresSafeArea()
			.opacity(viewModel.isLoading ? 1 : 0)
		)
		.navigationViewStyle(StackNavigationViewStyle())
		.partialSheet(isPresented: $showMoreOptions) {
			moreOptionsView
		}
		.partialSheet(isPresented: $showEditAvatarSheet) {
			editAvatarSheet
		}
		.sheet(isPresented: $showImagePicker, onDismiss: {
			showImagePicker = false
			if newImage != nil {
				viewModel.isPhotoChanged = true
				showSaveAvatarSheet = true
				viewModel.newPhoto = newImage
			}
		}, content: {
			ImagePicker(isPresented: $showImagePicker, image: $newImage)
				.onAppear {
					newImage = nil
				}
		})
		.partialSheet(isPresented: $showSaveAvatarSheet) {
			saveAvatarSheet
		}
		.alert(isPresented: $showLogoutPopUp, content: {
			let cancelAction = Alert.Button.default(Text("cancel".uppercased()))
			let okAction = Alert.Button.destructive(Text("ok".uppercased())) {
				viewModel.logoutUser()
			}
			return Alert(title: Text("Are you sure you want to logout?"), primaryButton: cancelAction, secondaryButton: okAction)
		})
		.sheet(isPresented: $showCMSPage) {
			CMSView(url: viewModel.selectedPage.pageLink)
		}
		.commonErrorPopup(isPresented: $viewModel.isErrorPresented, error: viewModel.commonError, dismissCallback: { viewModel.commonError = nil })
		.onAppear {
			viewModel.fetchProfile()
		}
	}

	private var header: some View {
		HStack(spacing: 0) {
			Spacer()
			Button {
				showMoreOptions = true
			} label: {
				MoreButton()
					.frame(width: 19, height: 19)
			}
			.padding(.trailing, 23)
		}
	}

	var profileDetails: some View {
		HStack(spacing: 22) {
			let imagePath = viewModel.user?.avatar?.image?.medium
			ZStack(alignment: .trailing) {
				UserProfileView(name: viewModel.user?.username, imageUrl: imagePath, radius: 83)
			}
			.onTapGesture {
				showEditAvatarSheet = true
			}

			VStack(alignment: .leading, spacing: 2) {
				StyledText(
					viewModel.user?.username ?? "",
					font: UIFont.appFont(size: 22, weight: .bold),
					style: .gradient
				)
				HStack(spacing: 6) {
					Circle()
						.fill(Color.green)
						.frame(width: 13, height: 13)
						.overlay(Circle().stroke(.white, lineWidth: 2))
					StyledText(
						"Online",
						font: UIFont.appFont(size: 15),
						style: .regular
					)
				}
			}
			Spacer()
		}
	}

	var userDetailsButtonList: some View {
		VStack(spacing: 12) {
			StyledText(
				"Details",
				font: UIFont.appFont(size: 16),
				color: R.color.black.color
			)
			.frame(maxWidth: .infinity, alignment: .leading)
			.padding(.leading, 26)

			optionButton(ProfileUpdateState.displayName.title, value: viewModel.user?.username ?? "") {
				updateStage = .displayName
				shouldNavigate = true
			}
			optionButton(ProfileUpdateState.fullName.title, value: viewModel.user?.firstName ?? "") {
				updateStage = .fullName
				shouldNavigate = true
			}
			optionButton(ProfileUpdateState.email.title, value: viewModel.user?.email ?? "") {
				updateStage = .email
				shouldNavigate = true
			}
			optionButton(ProfileUpdateState.password.title, value: "● ● ● ● ● ●") {
				updateStage = .password
				shouldNavigate = true
			}

			NavigationLink(isActive: $shouldNavigate, destination: {
				UpdateProfileView(
					profileViewModel: viewModel,
					updateStage: updateStage,
					showNavigation: $showNavigationBar
				)
			}, label: { EmptyView() })
		}
	}

	func optionButton(_ title: String, value: String, icon: Image? = nil, _ onTap: @escaping () -> Void) -> some View {
		return Button(action: onTap) {
			HStack {
				StyledText(title, font: UIFont.appFont(size: 14))
					.padding(.leading, 12)
				Spacer()
				StyledText(
					value,
					font: R.font.karlaRegular(size: 14),
					color: R.color.black.color.opacity(0.2)
				)
				.multilineTextAlignment(.trailing)
				.padding(.trailing, 10)
				R.image.rightArrow.image
					.padding(.trailing, 15)
			}
			.padding(.leading, 10)
		}
		.frame(height: 49)
		.gradientCapsuleBorder
		.padding(.horizontal, 12)
	}

	private var moreOptionsView: some View {
		VStack(alignment: .leading) {
			ButtonWithLeftImage("Terms and Conditions", leftImage: R.image.iconTermsAndConditions.image) {
				viewModel.selectedPage = .termsAndCondition
				showCMSPage = true
				showMoreOptions = false
			}

			ButtonWithLeftImage("Share this App", leftImage: R.image.iconShareApp.image) {
				showMoreOptions = false
				actionSheet()
			}

			ButtonWithLeftImage("Contact Us", leftImage: R.image.channels.image) {
				showCMSPage = false
				showMoreOptions = false
                openContactUS()
            }
            
            ButtonWithLeftImage("About Us", leftImage: R.image.profileIconActive.image) {
                viewModel.selectedPage = .aboutUs
                showCMSPage = true
                showMoreOptions = false
            }

			ButtonWithLeftImage("Log Out", leftImage: R.image.iconLogout.image) {
				showLogoutPopUp = true
				showMoreOptions = false
			}
            HStack(alignment: .center) {
                Spacer()
                    .frame(maxWidth: .infinity)
                ImageButtonWithCorner(image:  R.image.facebook.image) {
                    if let url = URL(string: "https://www.facebook.com") {
                        UIApplication.shared.open(url)
                    }
                }
                ImageButtonWithCorner(image: R.image.instagram.image) {
                    if let url = URL(string: "https://www.instagram.com") {
                        UIApplication.shared.open(url)
                    }
                }
                ImageButtonWithCorner(image: R.image.telegram.image) {
                    if let url = URL(string: "https://telegram.org") {
                        UIApplication.shared.open(url)
                    }
                }
                ImageButtonWithCorner(image: R.image.twitter.image) {
                    if let url = URL(string: "https://mobile.twitter.com") {
                        UIApplication.shared.open(url)
                    }
                }
                ImageButtonWithCorner(image: R.image.youtube.image) {
                    if let url = URL(string: "https://www.youtube.com") {
                        UIApplication.shared.open(url)
                    }
                }
                Spacer()
                    .frame(maxWidth: .infinity)
            }
            .padding(.top, 30)
            .padding(.bottom, 30)
            
		}
		.padding(.top, 15)
	}

	private var editAvatarSheet: some View {
		VStack(spacing: 0) {
			LargeCapsuleButton(
				"Remove Profile Picture",
				style: .black
			) {
				showEditAvatarSheet = false
				viewModel.isProfilePicRemoved = true
				viewModel.save()
			}
			.padding(.top, 21)

			LargeCapsuleButton(
				"Replace Profile Picture",
				style: .blue
			) {
				showEditAvatarSheet = false
				showImagePicker = true
			}
			.padding(.top, 6)

			Button {
				showEditAvatarSheet = false
			} label: {
				StyledText(
					"Cancel",
					font: UIFont.appFont(size: 14, weight: .bold),
					style: .gradient
				)
				.frame(height: 21)
			}
			.padding(.top, 14)
		}
		.padding(.horizontal, 12)
	}
    
	private var saveAvatarSheet: some View {
		VStack(spacing: 0) {
			LargeCapsuleButton(
				"Save Profile Picture",
				style: .gradient
			) {
				showSaveAvatarSheet = false
				viewModel.save()
			}
			.padding(.top, 33)

			Button {
				showSaveAvatarSheet = false
				viewModel.newPhoto = nil
			} label: {
				StyledText(
					"Don't Save",
					font: UIFont.appFont(size: 14, weight: .bold),
					color: R.color.errorRed.color,
					style: .regular
				)
				.frame(height: 21)
			}
			.padding(.top, 14)
		}
		.padding(.horizontal, 12)
	}

	private var userCommunities: some View {
		VStack {
			VStack {
				StyledText(
					"Your Communities",
					font: R.font.karlaRegular(size: 16),
					color: R.color.black.color
				)
				.frame(maxWidth: .infinity, alignment: .leading)
				Spacer().frame(height: 16, alignment: .center)
			}
			.padding(EdgeInsets(top: 0, leading: 26, bottom: 0, trailing: 20))
			ScrollView(.horizontal) {
				HStack(spacing: 12) {
					ForEach(0 ..< 5) { _ in
						communityView
					}
				}
				.padding(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
			}
		}
	}

	private var communityView: some View {
		ZStack {
			RoundedRectangle(cornerRadius: 24, style: .continuous)
				.fill(.yellow)
			VStack(spacing: 20) {
				HStack {
					R.image.avatar.image
						.resizable()
						.scaledToFill()
						.frame(width: 44, height: 44, alignment: .center)
						.overlay(Circle().stroke(lineWidth: 2).fill(.white))
					VStack {
						StyledText(
							"Bitcoin",
							font: UIFont.appFont(size: 16, weight: .bold),
							color: .white,
							kerning: 0.2
						)
						.frame(maxWidth: .infinity, alignment: .leading)

						StyledText(
							"Administrator",
							font: UIFont.appFont(size: 13),
							color: .white,
							kerning: 0.2
						)
						.frame(maxWidth: .infinity, alignment: .leading)
					}
				}
				Button {
					// Code
				} label: {
					StyledText(
						"Edit",
						font: UIFont.appFont(size: 14),
						color: .black,
						kerning: 0.32
					)
					.padding(.vertical, 10)
					.padding(.horizontal, 15)
					.frame(minWidth: 195, minHeight: 34)
					.background(Color.white)
					.clipShape(Capsule())
				}
			}
			.padding(EdgeInsets(top: 15, leading: 20, bottom: 20, trailing: 16))
		}
		.frame(width: 240, height: 130)
	}

	func actionSheet() {
		guard let urlShare = URL(string: "https://developer.apple.com/xcode/swiftui/") else { return }
		let activityVC = UIActivityViewController(activityItems: [urlShare], applicationActivities: nil)
		UIApplication.shared.windows.first?.rootViewController?.present(activityVC, animated: true, completion: nil)
	}
    func openContactUS() {
        let contactUsVC = ContactusVC.instantiate(fromAppStoryboard: .WalletPortfolio)
        contactUsVC.userstore = self.viewModel.userStore
        UIApplication.shared.windows.first?.rootViewController?.present(contactUsVC, animated: true, completion: nil)
    }
}

// struct ProfileView_Previews: PreviewProvider {
//	static var previews: some View {
//		ProfileView()
//	}
// }

enum CMSPages {
	case termsAndCondition
	case contactUs
    case aboutUs

	var pageLink: URL {
		switch self {
		case .termsAndCondition:
			return URL(string: "https://cryb.com/terms-conditions/")!
		case .contactUs:
			return URL(string: "https://cryb.com/contact-us/")!
        case .aboutUs:
            return URL(string: "https://cryb-fe-dev.devtomaster.com/about")!
		}
	}
}

enum ProfileUpdateState {
	case displayName, fullName, email, password

	var title: String {
		switch self {
		case .displayName:
			return "Display Name"
		case .fullName:
			return "Full Name"
		case .email:
			return "Email"
		case .password:
			return "Password"
		}
	}

	var navTitle: String {
		switch self {
		case .displayName:
			return "Display Name"
		case .fullName:
			return "Full Name"
		case .email:
			return "Update Email"
		case .password:
			return "Reset Password"
		}
	}
}
