import Foundation

enum BookingState {

    case setA
    case setB
    case book

    var buttonTitle: String {

        switch self {

        case .setA:
            return "Set A"

        case .setB:
            return "Set B"

        case .book:
            return "Book"
        }
    }
}

