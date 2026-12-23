/// Raw values are persisted with the user's shortcuts: do not rename them.
public enum WindowAction: String, CaseIterable, Sendable {
    case leftHalf, rightHalf, centerHalf, topHalf, bottomHalf
    case maximize, almostMaximize
    case nextDisplay, previousDisplay
    case firstThird, centerThird, lastThird
    case firstTwoThirds, centerTwoThirds, lastTwoThirds
    case firstFourth, secondFourth, thirdFourth, lastFourth
    case firstThreeFourths, centerThreeFourths, lastThreeFourths
}

extension WindowAction {
    public var title: String {
        switch self {
        case .leftHalf: "Left"
        case .rightHalf: "Right"
        case .centerHalf: "Center"
        case .topHalf: "Top"
        case .bottomHalf: "Bottom"
        case .maximize: "Maximize"
        case .almostMaximize: "Almost Maximize"
        case .nextDisplay: "Next Display"
        case .previousDisplay: "Previous Display"
        case .firstThird: "First Third"
        case .centerThird: "Center Third"
        case .lastThird: "Last Third"
        case .firstTwoThirds: "First Two Thirds"
        case .centerTwoThirds: "Center Two Thirds"
        case .lastTwoThirds: "Last Two Thirds"
        case .firstFourth: "First Fourth"
        case .secondFourth: "Second Fourth"
        case .thirdFourth: "Third Fourth"
        case .lastFourth: "Last Fourth"
        case .firstThreeFourths: "First Three Fourths"
        case .centerThreeFourths: "Center Three Fourths"
        case .lastThreeFourths: "Last Three Fourths"
        }
    }

    public var placement: Placement {
        switch self {
        case .leftHalf: .strip(.horizontal, start: 0, length: 1 / 2)
        case .rightHalf: .strip(.horizontal, start: 1 / 2, length: 1 / 2)
        case .centerHalf: .strip(.longest, start: 1 / 4, length: 1 / 2)
        case .topHalf: .strip(.vertical, start: 0, length: 1 / 2)
        case .bottomHalf: .strip(.vertical, start: 1 / 2, length: 1 / 2)
        case .maximize: .centered(scale: 1)
        case .almostMaximize: .centered(scale: 0.9)
        case .nextDisplay: .display(offset: 1)
        case .previousDisplay: .display(offset: -1)
        case .firstThird: .strip(.longest, start: 0, length: 1 / 3)
        case .centerThird: .strip(.longest, start: 1 / 3, length: 1 / 3)
        case .lastThird: .strip(.longest, start: 2 / 3, length: 1 / 3)
        case .firstTwoThirds: .strip(.longest, start: 0, length: 2 / 3)
        case .centerTwoThirds: .strip(.longest, start: 1 / 6, length: 2 / 3)
        case .lastTwoThirds: .strip(.longest, start: 1 / 3, length: 2 / 3)
        case .firstFourth: .strip(.longest, start: 0, length: 1 / 4)
        case .secondFourth: .strip(.longest, start: 1 / 4, length: 1 / 4)
        case .thirdFourth: .strip(.longest, start: 1 / 2, length: 1 / 4)
        case .lastFourth: .strip(.longest, start: 3 / 4, length: 1 / 4)
        case .firstThreeFourths: .strip(.longest, start: 0, length: 3 / 4)
        case .centerThreeFourths: .strip(.longest, start: 1 / 8, length: 3 / 4)
        case .lastThreeFourths: .strip(.longest, start: 1 / 4, length: 3 / 4)
        }
    }

    /// Display order for the menu and the settings window.
    public static let groups: [[WindowAction]] = [
        [.leftHalf, .rightHalf, .centerHalf, .topHalf, .bottomHalf],
        [.maximize, .almostMaximize],
        [.nextDisplay, .previousDisplay],
        [.firstThird, .centerThird, .lastThird, .firstTwoThirds, .centerTwoThirds, .lastTwoThirds],
        [
            .firstFourth, .secondFourth, .thirdFourth, .lastFourth,
            .firstThreeFourths, .centerThreeFourths, .lastThreeFourths,
        ],
    ]
}
