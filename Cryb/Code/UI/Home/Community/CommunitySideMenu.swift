//
//  CommunitySideMenu.swift
//  Cryb
//
//  Created by Pierre-Antoine Fagniez on 23/03/2022.
//

import SwiftUI

struct CommunitySideMenu: View {
    let userCommunities: [UserCommunity]
    @Binding var showCommunitiesMenu: Bool
    var userstore: UserStore
    @Binding var showPrivateChat: Bool
    let onTapCommunity: (UserCommunity) -> Void
    let onTapCommunityOptions: (UserCommunity) -> Void
    let onTapPrivatechat: (UserStore) -> Void
   
    var body: some View
    {
        VStack {
            HStack(spacing: 0) {
                Spacer()
                Button(action:  {
                    onTapPrivatechat(userstore)
                    showCommunitiesMenu = false
                    showPrivateChat = true
                }, label: {
                        R.image.channels.image
                }).padding(.trailing, 20)
            }
           // Spacer()
            ScrollView {
                if userCommunities.count > 0 {
                    ForEach(userCommunities, id: \.self) { userCommunity in
                        Button(action: {
                            onTapCommunity(userCommunity)
                            showCommunitiesMenu = false
                        }, label: {
                            HStack {
                                communityView(membership: userCommunity)
                                    .padding(.leading, 20)
                                Spacer()
                                Button(action: { onTapCommunityOptions(userCommunity) }, label: {
                                    MoreButton()
                                        .padding(.trailing, 24)
                                })
                            }
                        })
                        .padding(.bottom, 17)
                    }
                } else {
                    Spacer()
                    Spacer()
                    Spacer()
                    Text("No community joined yet")
                    Spacer()
                }
            }.padding(.top, 10)
        }
        .padding(.top, safeAreaInsets?.top)
        .padding(.bottom, 0)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .background(R.color.white.color.opacity(0.8))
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
}

