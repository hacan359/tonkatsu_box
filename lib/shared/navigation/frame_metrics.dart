/// Height of the title row a sub-screen draws when no frame is around to
/// take its title and back button.
const double kFrameTitleRowHeight = 44;

/// Round buttons in the top zone: back, settings, the magnifier.
const double kFrameZoneButtonSize = 40;

const double kFrameSearchFieldHeight = 38;

/// Below this the search field cannot show its icon and a few letters.
const double kFrameSearchFieldMinWidth = 72;

/// A sub-screen title in the zone is clipped past this, so the search field
/// keeps its room.
const double kFrameTitleMaxWidth = 260;

/// Horizontal inset of the top zone's content from the panel edge.
const double kFrameZoneInset = 10;

/// Stronger than a modal's: icons must read over any poster under a bar.
const double kFrameFloatingBlurSigma = 14;
