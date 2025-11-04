//
//  GameDTO.swift
//  FreeGamesCatalog
//
//  Created by Jorge Duque on 31/10/25.
//

// Model for a FreetoGame catalog item

import Foundation

// API payload mapped to Swift
struct GameDTO: Codable, Identifiable {
    let id: Int
    let title: String
    let thumbnail: String
    let summary: String
    let genre: String
    let platform: String
    let developer: String
    let publisher: String
    let release_date: String
    let freetogame_profile_url: String

    private enum CodingKeys: String, CodingKey {
        case id
        case title
        case thumbnail
        case summary = "short_description"
        case genre
        case platform
        case developer
        case publisher
        case release_date
        case freetogame_profile_url
    }
}

