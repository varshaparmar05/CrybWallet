//
//  CommunityView.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 11/02/2022.
//

import StreamChat
import SwiftUI

struct CommunityView: View {
    
    @StateObject private var viewModel: CommunityViewModel
    @Binding private var showNavigationBar: Bool
    @Binding var showPrivateChat: Bool
    private let onTapDiscover: () -> Void
    private let channelRepository: ChannelRepository
    var userstore: UserStore
    init(communityStore: CommunityStore,
         userstore: UserStore,
         channelRepository: ChannelRepository,
         showNavigationBar: Binding<Bool>,
         showPrivatechat: Binding<Bool>,
         onTapDiscover: @escaping () -> Void) {
        _viewModel = StateObject(wrappedValue: CommunityViewModel(
            communityStore: communityStore,
            channelRepository: channelRepository
            
        ))
        Screen_id = 1
        print("id---->:::\(Screen_id)")
        _showNavigationBar = showNavigationBar
        self.userstore = userstore
        _showPrivateChat = showPrivatechat
        self.onTapDiscover = onTapDiscover
        self.channelRepository = channelRepository
    }
    
    var body: some View {
        CommunityContentView(
            channelRepository: viewModel.channelRepository,
            communityStore: viewModel.communityStore, userstore: userstore,
            showCommunitiesMenu: $viewModel.showCommunitiesMenu,
            showAdminSettings: $viewModel.showAdminSettings,
            isShowingDetailView: $viewModel.isShowingChatDetailView,
            selectedChannel: $viewModel.selectedChannel,
            communityState: viewModel.communityState,
            userCommunities: viewModel.userCommunities,
            currentCommunity: viewModel.currentCommunity,
            onTapCommunity: { viewModel.changeCurrentCommunity(community: $0) },
            onTapDiscover: onTapDiscover,
            retryLoading: viewModel.refreshUserCommunities,
            showNavigationBar: $showNavigationBar,
            onTapLeaveCommunity:viewModel.leaveCommunity
        )
        .fullScreenCover(isPresented: $viewModel.showAdminSettings) {
            if let community = viewModel.currentCommunity?.community {
                AdminFlow(
                    communityStore: viewModel.communityStore,
                    community: community,
                    channelRepository: channelRepository,
                    showSettings: $viewModel.showAdminSettings
                )
            } else {
                EmptyView()
                    .onAppear { viewModel.showAdminSettings = false }
            }
        }
    }
}

struct CommunityContentView: View {
    //	private let bottomPadding: CGFloat = 130
    @State private var selectedUserCommunity: UserCommunity?
    @State private var showOptionSheet: Bool = false
    @State private var showPrivateChat: Bool = false
    let channelRepository: ChannelRepository
    let communityStore: CommunityStore
    let userstore: UserStore
    @Binding var showCommunitiesMenu: Bool
    @Binding var showAdminSettings: Bool
    @Binding var isShowingDetailView: Bool
    @Binding var selectedChannel: Channel?
    var communityState: CommunityViewModel.CommunityState
    let userCommunities: [UserCommunity]
    var currentCommunity: UserCommunity?
    
    let onTapCommunity: (UserCommunity) -> Void
    let onTapDiscover: () -> Void
    let retryLoading: () -> Void
    @Binding var showNavigationBar: Bool
    @State var channelController: ChatChannelController?
    var channelChat:ChatChannel?
    let onTapLeaveCommunity: (UserCommunity) -> Void
    @ObservedObject var observer = Observer()
    var body: some View {
        GeometryReader { geo in
            ZStack {
                R.color.offWhite.color
                switch communityState {
                case .communities:
                    mainContent(geo: geo)
                case .empty:
                    CommunityEmptyView(onTapDiscover: onTapDiscover)
                case .loading:
                    loadingContent
                case .error:
                    HomeErrorResponseView(retry: retryLoading)
                case .privatechat:
                    PrivateChatView(userstore: userstore,showNavigationBar: $showNavigationBar) {
                                            
                    }
                }
                
            }
            .sideMenu(
                isShowing: $showCommunitiesMenu,
                width: geo.size.width - 70,
                padding: 6,
                menuContent: {
                    CommunitySideMenu(userCommunities: userCommunities, showCommunitiesMenu: $showCommunitiesMenu, userstore: userstore, showPrivateChat: $showPrivateChat, onTapCommunity: onTapCommunity, onTapCommunityOptions: { userCommunity in
                        selectedUserCommunity = userCommunity
                        showOptionSheet = true
                    },onTapPrivatechat: {userstore in
                        print("Hello")
                        showPrivateChat = true
                    }
                    )
                }
            ).onReceive(self.observer.$enteredForeground) { _ in
                if showCommunitiesMenu {
                    showNavigationBar = false
                    UserDefaultManager.shared.isMenuOpened = true
                }
                else {
                    if UserDefaultManager.shared.isMenuOpened {
                        showNavigationBar = true
                        UserDefaultManager.shared.isMenuOpened = false
                    }
                }
            }.onAppear()
      
        }
    }
    
    private func mainContent(geo: GeometryProxy) -> some View {
        NavigationView {
            VStack {
                Pager {
                    PagerPage(
                        title: "Channels",
                        view:
                            AnyView(
                                ChannelsView(
                                    repository: channelRepository,
                                    community: currentCommunity?.community ?? userCommunities.first?.community,
                                    didTapChannelItem: { selectedChannel in
                                        let cid = ChannelId(type: .team, id: selectedChannel.chatServiceId)
                                        let controller = ChatService.shared.chatClient.channelController(for: cid)
                                        controller.synchronize { error in
                                            channelController = controller
                                            self.selectedChannel = selectedChannel
                                            logOpenChannel()
                                            isShowingDetailView = true
                                        }
                                    }
                                )
                            )
                    )
                    PagerPage(
                        title: "Key Info",
                        view:
                            AnyView(InfoView(communityStore: communityStore))
                    )
                }
                .padding(.top, 16)
                
                NavigationLink(
                    isActive: $isShowingDetailView,
                    destination: {
                        if let channelController = channelController {
                            ChatView(userstore: userstore, channelController:channelController,showNavigationBar: $showNavigationBar) {
                                logSendMessage()
                            }
                        }
                    },
                    label: { EmptyView() }
                )
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarLeading) {
                    Button(action: {
                        withAnimation {
                            showCommunitiesMenu = true
                        }
                    }, label: {
                        BurgerMenuView()
                    })
                    if let currentCommunity = currentCommunity {
                        communityView(membership: currentCommunity)
                    }
                }
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    // TODO: Uncomment when implemented
                    VStack{
                        NavigationLink(destination:PrivateChatView(userstore: userstore,showNavigationBar: $showNavigationBar) {}, isActive: $showPrivateChat) { EmptyView() }
                        Button(action: {
                            self.showPrivateChat = true

                        }, label: {
//                            ZStack(alignment: .topTrailing) {
//                                R.image.notificationBell.image
//                                Circle()
//                                    .frame(width: 7, height: 7)
//                                    .foregroundColor(R.color.orange.color)
//                            }
                        })
                    }
//                    Button(action: {
//
//                    }, label: {
//
//                        ZStack(alignment: .topTrailing) {
//                            R.image.notificationBell.image
//                            Circle()
//                                .frame(width: 7, height: 7)
//                                .foregroundColor(R.color.orange.color)
//                        }
//                    })
                    
                    if let community = currentCommunity, community.member.isAdmin, communityState != .loading {
                        Button {
                            showAdminSettings = true
                        } label: {
                            R.image.settings.image
                        }
                    }
                    Button(action: {
                        if let currentCommunity = currentCommunity {
                            selectedUserCommunity = currentCommunity
                            showOptionSheet = true
                        }
                    }, label: {
                        MoreButton()
                            .frame(width: 19, height: 19)
                    })
                }
            }
        }
        .background(R.color.white.color.opacity(0.8)).navigationViewStyle(StackNavigationViewStyle())
        .if(showCommunitiesMenu) {
            $0.clipShape(RoundedRectangle(cornerRadius: 20))
        }
        .disabled(showCommunitiesMenu ? true : false)
        .accentColor(.black)
        .partialSheet(isPresented: $showOptionSheet) {
            communitySheetView
        }
    }
    
    
    
    
    private func communityView(membership: UserCommunity) -> some View {
        HStack(spacing: 0) {
            ImageView(imageURL: membership.community.coin.logo?.image?.medium)
                .frame(width: 31, height: 31)
                .clipShape(Circle())
            
            StyledText(membership.community.coin.name ?? "", font: R.font.karlaBold(size: 16)!)
                .padding(.leading, 8)
        }
    }
    
    private var communitySheetView: some View {
        VStack {
            ButtonWithLeftImage("Leave Community", leftImage: R.image.iconLogout.image) {
                if let selectedUserCommunity = selectedUserCommunity {
                    onTapLeaveCommunity(selectedUserCommunity)
                    showOptionSheet = false
                }
            }
        }
        .padding(.top, 20)
    }
    
    private var loadingContent: some View {
        HStack(alignment: .center) {
            Spacer()
            ProgressView()
            Spacer()
        }
    }
    
    private func logOpenChannel() {
        if let community = currentCommunity?.community, let channel = selectedChannel {
            Tracker.shared.logChannelOpen(community: community, channel: channel)
        }
    }
    
    private func logSendMessage() {
        if let community = currentCommunity?.community, let channel = selectedChannel {
            Tracker.shared.logSendMessage(community: community, channel: channel)
        }
    }
}

class Observer: ObservableObject {
    
    @Published var enteredForeground = true
    
    init() {
        if #available(iOS 13.0, *) {
            NotificationCenter.default.addObserver(self, selector: #selector(willEnterForeground), name: UIScene.willEnterForegroundNotification, object: nil)
        } else {
            NotificationCenter.default.addObserver(self, selector: #selector(willEnterForeground), name: UIApplication.willEnterForegroundNotification, object: nil)
        }
    }
    
    @objc func willEnterForeground() {
        enteredForeground.toggle()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}




