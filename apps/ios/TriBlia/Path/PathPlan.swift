import Foundation

/// Qué nodo del camino está encendido y cómo se ve cada uno. Va aparte de la
/// vista para poder probarlo.
///
/// - El camino empieza en el nivel que dio la prueba de ubicación: el nodo
///   encendido es el primero sin aprender desde ese nivel.
/// - Los niveles anteriores quedan abiertos: se pueden jugar, pero no
///   estorban.
enum PathPlan {
    enum NodeState: Equatable { case done, current, open, locked }

    static func currentID(_ verses: [PathVerse], completed: Set<String>, startLevel: String) -> String? {
        let start = Levels.rank(startLevel)
        return verses.first { Levels.rank($0.level) >= start && !completed.contains($0.id) }?.id
    }

    static func state(of verse: PathVerse, currentID: String?, completed: Set<String>, startLevel: String) -> NodeState {
        if completed.contains(verse.id) { return .done }
        if verse.id == currentID { return .current }
        if Levels.rank(verse.level) < Levels.rank(startLevel) { return .open }
        return .locked
    }
}
