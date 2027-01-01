import XCTest
import PuzzlePlatformUI

final class CrossPlatformVoiceComponentsTests: XCTestCase {
    func testSharedVoiceStatesAndTapTargetContract() {
        XCTAssertEqual(CrossPlatformVoiceTokens.minimumTapTarget, 48)
        XCTAssertEqual(CrossPlatformVoiceTokens.reducedMotionTransitionDuration, 0)
        XCTAssertEqual(CrossPlatformVoiceFeedbackState.listening.spokenLabel, "Listening")
        XCTAssertEqual(CrossPlatformVoiceFeedbackState.unavailable.spokenLabel, "Unavailable")
    }

    @MainActor
    func testCrossPlatformComponentsExposeResponsiveContent() {
        let statusPill = CrossPlatformVoiceStatusPill(state: .confirming)
        let statusCard = CrossPlatformStatusCard(title: "Puzzle", value: "Daily", supportingText: "Ready")
        let reviewCard = CrossPlatformReviewActionCard(
            title: "Confirm",
            summary: "Review this action",
            confirmLabel: "Continue",
            editLabel: "Edit",
            onConfirm: {},
            onEdit: {},
        )
        let instructionCard = CrossPlatformStepInstructionCard(
            step: 1,
            totalSteps: 3,
            title: "Select",
            instruction: "Choose a puzzle",
        )

        XCTAssertEqual(statusPill.state, .confirming)
        XCTAssertEqual(statusCard.value, "Daily")
        XCTAssertEqual(reviewCard.confirmLabel, "Continue")
        XCTAssertEqual(instructionCard.step, 1)
    }
}
