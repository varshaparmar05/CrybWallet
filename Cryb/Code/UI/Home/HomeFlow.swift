//
//  HomeScreen.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 11/02/2022.
//

import PartialSheet
import SwiftUI

struct HomeFlow: View {
    @EnvironmentObject private var partialSheet: PartialSheetManager
    
    let userStore: UserStore
    let communityStore: CommunityStore
    let channelRepository: ChannelRepository
    
    @State private var navState: NavState = .community
    @State private var showNavigationBar: Bool = true
    @State private var showPrivatechat: Bool = false
    
    init(userStore: UserStore, communityStore: CommunityStore, channelRepository: ChannelRepository) {
        self.userStore = userStore
        
        self.communityStore = communityStore
        self.channelRepository = channelRepository
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            R.color.offWhite.color
            switch navState {
            case .community:
                CommunityView(
                    communityStore: communityStore, userstore: userStore,
                    channelRepository: channelRepository,
                    showNavigationBar: $showNavigationBar, showPrivatechat: $showPrivatechat,
                    onTapDiscover: { navState = .discover }
                )
            case .discover:
                DiscoverView(communityStore: communityStore) {
                    navState = .community
                }
            case .wallet:
                WalletView(userstore: userStore, showNavigationBar: $showNavigationBar)
            case .profile:
                ProfileView(userStore: userStore, communityStore: communityStore, showNavigationBar: $showNavigationBar)
            }
            if showNavigationBar {
                NavigationBar(navState: navState, onClickTab: { state in
                    navState = state
                })
                .shadow(color: R.color.black.color.opacity(0.04), radius: 5)
            }
        }
        .ignoresSafeArea()
        .addPartialSheet(style: PartialSheetStyle.crybStyle)
    }
}
