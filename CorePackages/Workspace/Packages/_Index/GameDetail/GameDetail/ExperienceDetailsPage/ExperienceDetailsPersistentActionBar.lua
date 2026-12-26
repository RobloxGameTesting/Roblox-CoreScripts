local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local ButtonSize = Foundation.Enums.ButtonSize
local useTokens = Foundation.Hooks.useTokens

local GamePlayButton = require(parent.GamePlayButton)
local PlayButton = GamePlayButton.PlayButton
local usePlayButtonState = GamePlayButton.usePlayButtonState
local usePlayButtonContextualMessage = GamePlayButton.usePlayButtonContextualMessage
local PlayButtonContextualMessageImpressionsDetector = GamePlayButton.PlayButtonContextualMessageImpressionsDetector
local PlusEarlyAccessUpsellBanner = GamePlayButton.PlusEarlyAccessUpsellBanner

local ExperienceDetailsPageConstants = require(script.Parent.ExperienceDetailsPageConstants)
local ExperienceDetailsFallbackActionBar = require(script.Parent.Fallback.ExperienceDetailsFallbackActionBar)

local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiFeatureEntryPoint = SduiSharedUtilities.SduiFeatureEntryPoint
local UiStatus = SduiSharedUtilities.UiStatus
local useUiStatus = SduiSharedUtilities.useUiStatus

local AppPage = require(parent.RobloxAppEnums).AppPage

local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactServiceTags = require(parent.RoactServiceTags)

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppLaunchWhenLoadingEdp = SharedFlags.FFlagLuaAppLaunchWhenLoadingEdp
local FFlagEnableGameJoinEarlyAccess = SharedFlags.FFlagEnableGameJoinEarlyAccess
local FFlagEnableSplitPaneEDPFix = SharedFlags.FFlagEnableSplitPaneEDPFix
local FFlagSduiEdpPlayButtonShowedMaturityRating = require(GameDetail.Flags.FFlagSduiEdpPlayButtonShowedMaturityRating)

local text = FFlagEnableSplitPaneEDPFix
	and "col size-full-0 auto-y gap-small bg-surface-0 align-x-center padding-x-medium padding-top-medium"
	or "col size-full-0 auto-y gap-small bg-surface-0 align-x-center padding-x-medium padding-top-medium stroke-default"

local function PersistentActionBarContextualMessage(props)
	local roactService = useRoactService(RoactServiceTags.RoactNetworking)
	local tokens = useTokens()
	local ref = React.useRef(nil)

	local playButtonState = usePlayButtonState(roactService, props.universeId)
	local playButtonContextualMessage = usePlayButtonContextualMessage(
		props.universeId,
		playButtonState.playButtonState,
		playButtonState.playabilityStatus
	)

	if playButtonContextualMessage == nil or playButtonContextualMessage == "" then
		return nil
	end

	return React.createElement(
		View,
		{ tag = "size-full-0 auto-xy", LayoutOrder = 2, testId = "--edp-persistent-action-bar-contextual-message" },
		{
			Text = React.createElement(Text, {
				tag = "auto-xy text-body-medium text-wrap text-align-x-left",
				textStyle = tokens.Color.Content.Emphasis,
				Text = playButtonContextualMessage,
				ref = ref,
			}),
			ImpressionsDetector = React.createElement(PlayButtonContextualMessageImpressionsDetector, {
				containerRef = ref,
				universeId = props.universeId,
				playabilityStatus = playButtonState.playabilityStatus,
				contextualMessage = playButtonContextualMessage,
				pageContext = AppPage.GameDetail,
				scrollViewPositionChangedSignal = nil,
			}),
		}
	)
end

local function ExperienceDetailsPersistentActionBar(props)
	local isResolved
	if FFlagSduiEdpPlayButtonShowedMaturityRating then
		isResolved = useUiStatus(props.configKey) == UiStatus.Resolved
	end

	local playBtn = React.createElement(PlayButton, {
		universeId = props.universeId,
		referralSource = props.referralSource,
		launchSource = props.launchSource,
		experienceJoinData = props.experienceJoinData,
		useUIBloxButton = true,
		placeId = props.placeIdOverride,
		buttonSize = ButtonSize.Large,
		fillBehavior = Foundation.Enums.FillBehavior.Fill,
		launchWhenLoading = if FFlagLuaAppLaunchWhenLoadingEdp then true else nil,
		launchOnReleaseAfterUnmount = true,
		enableEarlyAccessPlusTooltip = if FFlagEnableGameJoinEarlyAccess then true else nil,
		enableEarlyAccessState = if FFlagEnableGameJoinEarlyAccess then true else nil,
		hasShownCompleteIarcRating = if FFlagSduiEdpPlayButtonShowedMaturityRating then isResolved else nil,
		testId = "--edp-persistent-play-button",
	})

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		[React.Change.AbsoluteSize] = props.onAbsoluteSizeChange,
	}, {
		Content = React.createElement(
			View,
			{
				tag = if FFlagEnableSplitPaneEDPFix then {
						[text] = true,
						["stroke-default"] = props.showOutline ~= false,
						["padding-bottom-xsmall"] = FFlagEnableGameJoinEarlyAccess,
					}
					elseif FFlagEnableGameJoinEarlyAccess then text .. " padding-bottom-xsmall"
					else text,
				testId = "--edp-persistent-action-bar",
			},
			{
				Row = React.createElement(
					View,
					{ tag = "row size-full-0 auto-y gap-small", LayoutOrder = 1 },
					{
						EntryPoint = React.createElement(SduiFeatureEntryPoint, {
							appPage = AppPage.GameDetail,
							configKey = props.configKey,
							identifier = ExperienceDetailsPageConstants.EDP_ACTION_BAR_IDENTIFIER,
							loadTimer = props.loadTimer,
							Size = UDim2.fromScale(0, 0),
							AutomaticSize = Enum.AutomaticSize.XY,
							LayoutOrder = 1,
							loadingSlot = React.createElement(ExperienceDetailsFallbackActionBar.Skeleton, {
								universeId = props.universeId,
								launchSource = props.launchSource,
								referralSource = props.referralSource,
								experienceJoinData = props.experienceJoinData,
								placeIdOverride = props.placeIdOverride,
							}),
							errorSlot = React.createElement(ExperienceDetailsFallbackActionBar.Error, {
								universeId = props.universeId,
								launchSource = props.launchSource,
								referralSource = props.referralSource,
								experienceJoinData = props.experienceJoinData,
								placeIdOverride = props.placeIdOverride,
							}),
						}),
						PersistentPlayButton = React.createElement(
							View,
							{ tag = "grow auto-y", LayoutOrder = 2 },
							{ PlayBtn = playBtn }
						),
					}
				),
				ContextualMessage = React.createElement(PersistentActionBarContextualMessage, {
					universeId = props.universeId,
				}),
				PlusUpsell = if FFlagEnableGameJoinEarlyAccess
					then React.createElement(PlusEarlyAccessUpsellBanner, {
						universeId = props.universeId,
						LayoutOrder = 3,
					})
					else nil,
			}
		),
	})
end

return React.memo(ExperienceDetailsPersistentActionBar)