//
//  Spell.swift
//  WakeSpell
//

enum Spell: CaseIterable {
    case lightning
    case tornado
    case shield

    var name: String {
        switch self {
        case .lightning: return "Éclair"
        case .tornado: return "Tornade"
        case .shield: return "Bouclier"
        }
    }

    var instruction: String {
        switch self {
        case .lightning: return "Donne un coup sec"
        case .tornado: return "Tourne vite le poignet"
        case .shield: return "Avant-bras à plat, puis à la verticale"
        }
    }
}
