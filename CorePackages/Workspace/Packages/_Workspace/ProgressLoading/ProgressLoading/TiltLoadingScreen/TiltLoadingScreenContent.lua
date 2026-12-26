local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local React = require(parent.React)

local TiltLoadingScreenView = require(script.Parent.TiltLoadingScreenView)
local useTiltLoadingScreenViewModel = require(script.Parent.Hooks.useTiltLoadingScreenViewModel)
local useLoadingScreenAnimation = require(script.Parent.Hooks.useLoadingScreenAnimation)
local useScreenSize = require(script.Parent.Hooks.useScreenSize)
local useViewportSettled = require(script.Parent.Hooks.useViewportSettled)

local FFlagLoadingScreenMilestones = require(parent.SharedFlags).FFlagLoadingScreenMilestones

local FFlagTiltLoadingScreenCompactLandscapeKeyart = require(ProgressLoading.Flags.FFlagTiltLoadingScreenCompactLandscapeKeyart)
local FFlagTiltLoadingScreenDelayCancelButton = require(ProgressLoading.Flags.FFlagTiltLoadingScreenDelayCancelButton)
local FFlagLoadingScreenRatingBadge = require(parent.SharedFlags).FFlagLoadingScreenRatingBadge
local Types = require(ProgressLoading.LoadingScreenMilestones.Types)
local ContentId = require(ProgressLoading.LoadingScreenMilestones.Constants).ContentId

local Types2 = require(script.Parent.Types)

local function TiltLoadingScreenContent(props)
	local screenSize = useScreenSize()
	local tiltLoadingScreenViewModel = useTiltLoadingScreenViewModel(
		props.placeId,
		screenSize,
		props.destinationUniverseId,
		props.getJoiningUniverseId
	)
	local showContent = useViewportSettled(screenSize)
	local state, setState
	if FFlagLoadingScreenMilestones then
		state, setState = React.useState(nil)
	end
	local v = FFlagLoadingScreenMilestones and showContent and not props.isDismissing
	local flag = tiltLoadingScreenViewModel.gameData ~= nil and tiltLoadingScreenViewModel.gameData.name ~= ""
	local flag2 = tiltLoadingScreenViewModel.gameData ~= nil and tiltLoadingScreenViewModel.gameData.creator ~= ""
	local flag3 = state ~= nil and state == tiltLoadingScreenViewModel.thumbnailUrl

	local onContentRevealComplete = if FFlagLoadingScreenMilestones
		then React.useCallback(function(p)
			local milestones = props.milestones
			local flag4 = p == ContentId.Title and flag
				or p == ContentId.Creator and flag2
				or p == ContentId.Thumbnail and flag3
			if flag4 and v and milestones then
				milestones.contentVisible(p)
			end
		end, { v, flag, flag2, flag3, props.milestones })
		else nil

	local animation = useLoadingScreenAnimation({
		reducedMotion = props.reducedMotion,
		contentReady = tiltLoadingScreenViewModel.gameData ~= nil and showContent,
		isDismissing = props.isDismissing,
		onEnterComplete = props.onEnterComplete,
		onContentRevealComplete = onContentRevealComplete,
	})

	if FFlagLoadingScreenMilestones then
		React.useEffect(function()
			if animation.title.reveal:getValue() == 1 and onContentRevealComplete then
				onContentRevealComplete(ContentId.Title)
			end
			if animation.creator.reveal:getValue() == 1 and onContentRevealComplete then
				onContentRevealComplete(ContentId.Creator)
			end
			if animation.keyart.coverTransparency:getValue() == 1 and onContentRevealComplete then
				onContentRevealComplete(ContentId.Thumbnail)
			end
		end, { animation, onContentRevealComplete })
	end

	return React.createElement(TiltLoadingScreenView, {
		isMobile = tiltLoadingScreenViewModel.isMobile,
		isCompactKeyart =
			if FFlagTiltLoadingScreenCompactLandscapeKeyart then tiltLoadingScreenViewModel.isCompactKeyart else nil,
		isDirectionalInput = props.isDirectionalInput,
		gamepadCancelIcon = props.gamepadCancelIcon,
		showCancelButton = if FFlagTiltLoadingScreenDelayCancelButton then props.showCancelButton else nil,
		chromeReveal = props.chromeReveal,
		animation = animation,
		gameData = tiltLoadingScreenViewModel.gameData,
		thumbnailUrl = tiltLoadingScreenViewModel.thumbnailUrl,
		onThumbnailLoaded = if FFlagLoadingScreenMilestones then setState else nil,
		isAutoTranslated = tiltLoadingScreenViewModel.isAutoTranslated,
		statusPanel = tiltLoadingScreenViewModel.statusPanel,
		onCancel = props.onCancel,
		safeAreaInsets = props.safeAreaInsets,
		showContent = showContent,
		ratingDisplay = if FFlagLoadingScreenRatingBadge then props.ratingDisplay else nil,
	})
end

return React.memo(TiltLoadingScreenContent)