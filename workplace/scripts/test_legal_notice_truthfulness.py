from __future__ import annotations

from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
REGISTRY_PATHS = (
    "workplace/modules/boardless_p2p_tabletop_platform/Sources/RoomBoardKit/RoomBoardLegalNotices.swift",
    "workplace/modules/crossword_and_word_hunt_platform/Sources/LexiconKit/LexiconLegalNotices.swift",
    "workplace/modules/indian_card_games_platform/Sources/IndianCardKit/GanjifaLegalNotices.swift",
    "workplace/modules/indian_games_platform/Sources/IndianGamesKit/PasaCowrieLegalNotices.swift",
    "workplace/modules/ios_puzzle_platform/Sources/PuzzlePlatformKit/PuzzleLegalNotices.swift",
    "workplace/modules/progressive_maze_games_platform/Sources/MazeGamesKit/MazeShiftLegalNotices.swift",
    "workplace/modules/tactile_puzzle_platform/Sources/TactilePlatformKit/KnotasLegalNotices.swift",
)
UI_PATHS = (
    "workplace/modules/boardless_p2p_tabletop_platform/Sources/RoomBoardUI/RoomBoardViews.swift",
    "workplace/modules/crossword_and_word_hunt_platform/Sources/LexiconUI/LexiconPrivacyAndDisclaimersView.swift",
    "workplace/modules/crossword_and_word_hunt_platform/App/LexiconForgeApp.swift",
    "workplace/modules/indian_card_games_platform/Sources/IndianCardUI/GanjifaPrivacyAndDisclaimersView.swift",
    "workplace/modules/indian_games_platform/Sources/IndianGamesUI/PasaCowriePrivacyAndDisclaimersView.swift",
    "workplace/modules/indian_games_platform/App/PasaCowrieApp.swift",
    "workplace/modules/ios_puzzle_platform/Sources/PuzzlePlatformUI/PuzzlePrivacyAndDisclaimersView.swift",
    "workplace/modules/progressive_maze_games_platform/Sources/MazeGamesUI/MazeShiftPrivacyAndDisclaimersView.swift",
    "workplace/modules/progressive_maze_games_platform/App/MazeShiftApp.swift",
    "workplace/modules/tactile_puzzle_platform/Sources/TactilePlatformUI/KnotasPrivacyAndDisclaimersView.swift",
    "workplace/modules/tactile_puzzle_platform/App/KnotasApp.swift",
)
UNSUPPORTED_ABSOLUTE_CLAIMS = (
    "100% on-device",
    "zero telemetry",
    "coppa safe",
    "coppa compliance",
    "fully coppa",
    "wcag 2.1 aaa",
    "wcag 2.2 aaa",
    "100% solvable",
    "cryptographic rng",
    "highest possible standards",
    "public domain rules",
)


def test_registry_versions_come_from_built_app_metadata() -> None:
    for relative_path in REGISTRY_PATHS:
        source = (ROOT / relative_path).read_text().lower()
        assert "cfbundleshortversionstring" in source, relative_path
        assert "effectivedate" in source and '"january 2027"' in source, relative_path


def test_current_legal_ui_has_no_stale_absolute_claim_badges() -> None:
    for relative_path in (*REGISTRY_PATHS, *UI_PATHS):
        source = (ROOT / relative_path).read_text().lower()
        for phrase in UNSUPPORTED_ABSOLUTE_CLAIMS:
            assert phrase not in source, f"{relative_path} still contains {phrase!r}"