//
//  NFTItemModel.swift
//  CrybWallet
//
//  Created by kaushal panchal on 17/05/22.
//

import Foundation
struct NFTItemModel: Codable {
    var success: Bool?
    var message: String?
    var result : ResultData?
}
struct ResultData : Codable {
    var nfts : Nft?
}

struct Nft : Codable {

    var cursor : String?
    var page : Int?
    var pageSize : Int?
    var result : [NFTItem]?
    var status : String?
    var total : Int?
    var explorerUrl : String?
    enum CodingKeys: String, CodingKey {
        case cursor = "cursor"
        case page = "page"
        case pageSize = "page_size"
        case result = "result"
        case status = "status"
        case total = "total"
        case explorerUrl = "explorerUrl"
    }
}

struct NFTItem : Codable {

    var amount : String?
    var blockNumber : String?
    var blockNumberMinted : String?
    var contractType : String?
    var lastMetadataSync : String?
    var lastTokenUriSync : String?
    var metadata : String?
    var name : String?
    var ownerOf : String?
    var symbol : String?
    var syncedAt : String?
    var tokenAddress : String?
    var tokenHash : String?
    var tokenId : String?
    var tokenUri : String?

    enum CodingKeys: String, CodingKey {
        case amount = "amount"
        case blockNumber = "block_number"
        case blockNumberMinted = "block_number_minted"
        case contractType = "contract_type"
        case lastMetadataSync = "last_metadata_sync"
        case lastTokenUriSync = "last_token_uri_sync"
        case metadata = "metadata"
        case name = "name"
        case ownerOf = "owner_of"
        case symbol = "symbol"
        case syncedAt = "synced_at"
        case tokenAddress = "token_address"
        case tokenHash = "token_hash"
        case tokenId = "token_id"
        case tokenUri = "token_uri"
    }
}
