import Foundation

extension Double {

    func rounded3() -> Double {

        (self * 1000).rounded() / 1000
    }
}

