local Analytics = require(script.Analytics)
local MediaSurfaceContext = require(script.Media.Components.MediaSurfaceContext)
local MediaTypes = require(script.Media.MediaTypes)

local CaptureKind = require(script.Enums.CaptureKind)
local FormFactor = require(script.Enums.FormFactor)
local LoadingState = require(script.Enums.LoadingState)
local MusicThumbnailIconSize = require(script.Enums.MusicThumbnailIconSize)
local ReactionSize = require(script.Enums.ReactionSize)
local ReactionType = require(script.Enums.ReactionType)

local GradientBackdrop = require(script.Components.GradientBackdrop)
local MusicThumbnailIcon = require(script.Components.MusicThumbnailIcon)
local Reaction = require(script.Components.Reaction.Reaction)
local ScrollingGridView = require(script.Components.ScrollingGridView)
local OverlayDisplay = require(script.Components.OverlayDisplay)
local TextOverlay = require(script.Components.TextOverlay)
local TextOverlayDisplay = require(script.Components.TextOverlayDisplay)
local StickerOverlay = require(script.Components.StickerOverlay)
local ReactionAssets = require(script.Components.Reaction.ReactionAssets)

local Performance = require(script.Performance)

local GetFFlagEnableMomentTextGeneration = require(script.Flags.GetFFlagEnableMomentTextGeneration)
local GetFFlagMomentsCreationSaveDraft = require(script.Flags.GetFFlagMomentsCreationSaveDraft)
local GetFFlagMomentsStickerButton = require(script.Flags.GetFFlagMomentsStickerButton)
local GetFFlagMomentsUseUploadPostAsync = require(script.Flags.GetFFlagMomentsUseUploadPostAsync)
local FFlagMomentsFeedMediaLoadAttemptedEvent = require(script.Flags.FFlagMomentsFeedMediaLoadAttemptedEvent)
local FFlagMomentsVideoPermissionContextFix = require(script.Flags.FFlagMomentsVideoPermissionContextFix)
local FFlagMomentTextGenerationFilteredSignal = require(script.Flags.FFlagMomentTextGenerationFilteredSignal)
local FFlagMomentsCreationGalleryExitAnalytics = require(script.Flags.FFlagMomentsCreationGalleryExitAnalytics)
local FFlagMomentsTextOverlayV2Redesign = require(script.Flags.FFlagMomentsTextOverlayV2Redesign)
local FFlagMomentsSmartVideoFill = require(script.Flags.FFlagMomentsSmartVideoFill)
local FFlagMomentsAudioSaveButton = require(script.Flags.FFlagMomentsAudioSaveButton)
local FFlagMomentsParentTimeLimit = require(script.Flags.FFlagMomentsParentTimeLimit)
local FFlagMomentsTextOverlayChipGrowAboveKeyboard = require(script.Flags.FFlagMomentsTextOverlayChipGrowAboveKeyboard)
local FFlagMomentsTextOverlayEdgeClipFix = require(script.Flags.FFlagMomentsTextOverlayEdgeClipFix)
local GetFFlagMomentsCoachmarkPersistence = require(script.Flags.GetFFlagMomentsCoachmarkPersistence)
local GetFIntMomentsCoachmarkMaxImpressions = require(script.Flags.GetFIntMomentsCoachmarkMaxImpressions)
local GetFIntMomentsCoachmarkAutoDismissSeconds = require(script.Flags.GetFIntMomentsCoachmarkAutoDismissSeconds)

local function canRenderNativeMoments(data)
	return data.isTabEnabled or data.isFlyoutEntryEnabled and data.platformIntegrationEnabled
end

local function useMomentsGating(...)
	return require(script.Hooks.useMomentsGating)(...)
end

return {
	Analytics = Analytics,
	canRenderNativeMoments = canRenderNativeMoments,
	Flags = {
		GetFFlagEnableMomentTextGeneration = GetFFlagEnableMomentTextGeneration,
		GetFFlagMomentsCreationSaveDraft = GetFFlagMomentsCreationSaveDraft,
		GetFFlagMomentsStickerButton = GetFFlagMomentsStickerButton,
		FFlagMomentsFeedMediaLoadAttemptedEvent = FFlagMomentsFeedMediaLoadAttemptedEvent,
		FFlagMomentsVideoPermissionContextFix = FFlagMomentsVideoPermissionContextFix,
		FFlagMomentTextGenerationFilteredSignal = FFlagMomentTextGenerationFilteredSignal,
		FFlagMomentsCreationGalleryExitAnalytics = FFlagMomentsCreationGalleryExitAnalytics,
		FFlagMomentsTextOverlayV2Redesign = FFlagMomentsTextOverlayV2Redesign,
		FFlagMomentsSmartVideoFill = FFlagMomentsSmartVideoFill,
		FFlagMomentsAudioSaveButton = FFlagMomentsAudioSaveButton,
		FFlagMomentsParentTimeLimit = FFlagMomentsParentTimeLimit,
		FFlagMomentsTextOverlayChipGrowAboveKeyboard = FFlagMomentsTextOverlayChipGrowAboveKeyboard,
		FFlagMomentsTextOverlayEdgeClipFix = FFlagMomentsTextOverlayEdgeClipFix,
		GetFFlagMomentsUseUploadPostAsync = GetFFlagMomentsUseUploadPostAsync,
		GetFFlagMomentsCoachmarkPersistence = GetFFlagMomentsCoachmarkPersistence,
		GetFIntMomentsCoachmarkMaxImpressions = GetFIntMomentsCoachmarkMaxImpressions,
		GetFIntMomentsCoachmarkAutoDismissSeconds = GetFIntMomentsCoachmarkAutoDismissSeconds,
	},
	Components = {
		GradientBackdrop = GradientBackdrop,
		MusicThumbnailIcon = MusicThumbnailIcon,
		Reaction = Reaction,
		OverlayDisplay = OverlayDisplay,
		TextOverlay = TextOverlay,
		TextOverlayDisplay = TextOverlayDisplay,
		StickerOverlay = StickerOverlay,
		ReactionAssets = ReactionAssets,
	},
	Enums = {
		CaptureKind = CaptureKind,
		FormFactor = FormFactor,
		LoadingState = LoadingState,
		MusicThumbnailIconSize = MusicThumbnailIconSize,
		ReactionSize = ReactionSize,
		ReactionType = ReactionType,
	},
	Hooks = {
		useDeviceInsets = require(script.Hooks.useDeviceInsets),
		useFormFactor = require(script.Hooks.useFormFactor),
		useImageLoadingState = require(script.Hooks.useImageLoadingState),
		useIsMultiTouchActive = require(script.Hooks.useIsMultiTouchActive),
		useMomentsGating = useMomentsGating,
		useScreenSize = require(script.Hooks.useScreenSize),
		useStatusBarHeight = require(script.Hooks.useStatusBarHeight),
		useTextOverlayPreviewGestures = require(script.Hooks.useTextOverlayPreviewGestures),
		useToggleState = require(script.Hooks.useToggleState),
	},

	ScrollingGridView = ScrollingGridView,
	Media = {
		createMediaPreloadCoordinator = require(script.Media.createMediaPreloadCoordinator),
		mediaTelemetry = require(script.Media.Telemetry.mediaTelemetry),
		selectPreloadPolicy = require(script.Media.Preload.selectPreloadPolicy),
		MediaPreloadProvider = require(script.Media.Components.MediaPreloadProvider),
		MediaSurfaceContext = MediaSurfaceContext,
		MomentMediaView = require(script.Media.Components.MomentMediaView),
		MomentMediaTile = require(script.Media.Components.MomentMediaTile),
		useMomentMediaController = require(script.Media.Components.useMomentMediaController),
		feedPlaybackSuspension = require(script.Media.feedPlaybackSuspension),
		reportModalCovering = require(script.Media.reportModalCovering),
		audioDuckingFastInts = require(script.Media.audioDuckingFastInts),
	},
	Performance = Performance,
	Stores = {
		GetMomentsCapabilities = require(script.Stores.GetMomentsCapabilities),
	},
	Utils = {
		clampOverlayPosition = require(script.Utils.clampOverlayPosition),
		clampTextOverlayPosition = require(script.Utils.clampOverlayPosition),
		getCropSize = require(script.Utils.getCropSize),
		getEasingNumberSequence = require(script.Utils.getEasingNumberSequence),
		getFitSize = require(script.Utils.getFitSize),
		getScale = require(script.Utils.getScale),
		getSmartFillScaleType = require(script.Utils.getSmartFillScaleType),
		isStudio = require(script.Utils.isStudio),
		logMomentsLayerExposure = require(script.Utils.logMomentsLayerExposure),
		Oklab = require(script.Utils.Oklab),
	},

	["jest.config"] = script["jest.config"],
}