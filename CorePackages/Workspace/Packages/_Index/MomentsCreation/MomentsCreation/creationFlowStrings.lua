local MomentsCreation = script:FindFirstAncestor("MomentsCreation")

local FFlagMomentsReframeTool = require(MomentsCreation.Flags.FFlagMomentsReframeTool)

local FFlagMomentsTextOverlayDragToDeleteRefinement = require(MomentsCreation.Flags.FFlagMomentsTextOverlayDragToDeleteRefinement)

local CreationFlowStrings = {
	CommunityStandardsText = "Feature.Moments.Description.CommunityStandards",
	CreationTooltip = "Feature.Moments.Disclaimer.EveryoneMoments",
	EditingCtaMusic = "Feature.Moments.Label.Music",
	GeneralAllChipLabel = "Feature.Moments.Label.All",
	GeneralCtaBack = "Feature.Moments.Action.Back",
	GeneralCtaCancel = "Feature.Moments.Action.Cancel",
	GeneralCtaDone = "Feature.Moments.Action.Done",
	GeneralCtaLeave = "Feature.Moments.Action.Leave",
	GeneralCtaOk = "Feature.Moments.Action.Ok",
	GeneralCtaRetry = "Feature.Moments.Action.Retry",
	GeneralCtaReturn = "Feature.Moments.Action.Back",
	GeneralCtaSave = "Feature.Moments.Action.Save",
	GeneralCtaShowMore = "Feature.Moments.Action.ShowMore",
	GeneralEmptyStateText = "Feature.Moments.Description.EmptyCapturesLibrary",
	GeneralPhotosChipLabel = "Feature.Moments.Label.Photos",
	GeneralSearchPlaceholder = "Feature.Moments.Label.Search",
	GeneralVideosChipLabel = "Feature.Moments.Label.Videos",

	GenerateTextCta = "Feature.Moments.Action.GenerateText",
	GenerateTextOptionsTitle = "Feature.Moments.Title.GenerateTextOptions",
	ToneCinematic = "Feature.Moments.Label.Tone.Cinematic",
	ToneFunny = "Feature.Moments.Label.Tone.Funny",
	ToneHeading = "Feature.Moments.Label.Tone",
	ToneHype = "Feature.Moments.Label.Tone.Hype",
	ToneNeutral = "Feature.Moments.Label.Tone.Neutral",
	LeaveMomentCreationBody = "Feature.Moments.Description.LeaveMomentsCreation",
	LeaveMomentCreationTitle = "Feature.Moments.Title.LeaveMomentCreation",
	MusicNoResults = "Feature.Moments.Description.NoMusicResults",
	MusicSearchError = "Feature.Moments.Label.Error",

	MusicSavedEmptySubtitle = "Feature.Catalog.Message.Favorites.Empty",
	MusicSavedEmptyTitle = "Feature.Moments.Description.NothingHereYet",
	MusicTabTrending = "Feature.Moments.Label.FeedTrending",
	PublishingAllowComments = "Feature.Moments.Label.AllowComments",
	PublishingCtaContinue = "Feature.Moments.Action.Continue",
	PublishingCtaPrimary = "Feature.Moments.Action.Post",
	PublishingCtaReturn = "Feature.Moments.Action.Back",
	PublishingCtaSecondary = "Feature.Moments.Action.Back",
	PublishingDescription = "Feature.Moments.Description.PublishMoment",
	StayFriendlyModeration = "Feature.Moments.Label.StayFriendlyModeration",
}

if FFlagMomentsTextOverlayDragToDeleteRefinement then
	CreationFlowStrings.TextOverlayDragHereToDelete = "Feature.Moments.Label.DragHereToDelete"
end

if FFlagMomentsReframeTool then
	CreationFlowStrings.ReframeBadgeLabel = "Feature.Moments.Reframe.Badge.Label"
	CreationFlowStrings.ReframeTitle = "Feature.Moments.Reframe.Editor.Title"
	CreationFlowStrings.ReframeCropHeading = "Feature.Moments.Reframe.Editor.Section.Frame"
	CreationFlowStrings.ReframeCameraHeading = "Feature.Moments.Reframe.Editor.Section.Camera"
	CreationFlowStrings.ReframeAdjustHeading = "Feature.Moments.Reframe.Editor.Section.Adjust"
	CreationFlowStrings.ReframeReset = "Feature.Moments.Reframe.Editor.Reset"
	CreationFlowStrings.ReframeDiscardTitle = "Feature.Moments.Reframe.Editor.DiscardTitle"
	CreationFlowStrings.ReframeDiscardBody = "Feature.Moments.Reframe.Editor.DiscardBody"
	CreationFlowStrings.ReframeDistance = "Feature.Moments.Reframe.Editor.Section.Distance"
	CreationFlowStrings.ReframeDistanceClose = "Feature.Moments.Reframe.Distance.Close"
	CreationFlowStrings.ReframeDistanceFar = "Feature.Moments.Reframe.Distance.Far"
	CreationFlowStrings.ReframeReverseDirection = "Feature.Moments.Reframe.Editor.ReverseDirection"
	CreationFlowStrings.ReframeModeOriginal = "Feature.Moments.Reframe.Preset.YourCamera"
	CreationFlowStrings.ReframeModeFollow = "Feature.Moments.Reframe.Preset.Follow"
	CreationFlowStrings.ReframeModeFront = "Feature.Moments.Reframe.Preset.Front"
	CreationFlowStrings.ReframeModeAbove = "Feature.Moments.Reframe.Preset.Above"
	CreationFlowStrings.ReframeModeOrbit = "Feature.Moments.Reframe.Preset.Orbit"
	CreationFlowStrings.ReframeModeDrone = "Feature.Moments.Reframe.Preset.Drone"
	CreationFlowStrings.ReframeModeAction = "Feature.Moments.Reframe.Preset.Action"
end

return CreationFlowStrings