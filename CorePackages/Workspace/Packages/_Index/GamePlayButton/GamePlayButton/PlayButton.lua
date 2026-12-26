local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent
local IXPService = game:GetService("IXPService")

local tutils = require(parent.tutils)
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local useBreakpointXOrSmaller = Responsive.useBreakpointXOrSmaller
local RobloxAppHooks = require(parent.RobloxAppHooks)
local useRoactService = RobloxAppHooks.useRoactService
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useLocalization = require(parent.Localization).Hooks.useLocalization

local UIBlox = require(parent.UIBlox)
local MenuDirection = UIBlox.App.Menu.MenuDirection

local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local GameProductInfoRodux = require(parent.GameProductInfoRodux)
local GamesProductInfoReducer = GameProductInfoRodux.GamesProductInfoReducer

local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local useOnPlayButtonCallback = require(script.Parent.useOnPlayButtonCallback)
local useOnPlaySquadButtonCallback = require(script.Parent.useOnPlaySquadButtonCallback)
local usePlayButtonState = require(script.Parent.usePlayButtonState)
local useEarlyAccessCaption = require(script.Parent.EarlyAccess.useEarlyAccessCaption)
local LegacyPlayButton = require(script.Parent.LegacyPlayButton)
local PlayButtonGroupView = require(script.Parent.PlayButtonGroupView)
local PlayButtonStates = require(script.Parent.PlayButtonStates)

local AppUserLayers = require(parent.ExperimentLayers).AppUserLayers
local useUserExperiment = require(parent.RoactAppExperiment).useUserExperiment

local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled
local FFlagLuaAppUnifyPlayButtonAllSurfacesIxp = require(parent.SharedFlags).FFlagLuaAppUnifyPlayButtonAllSurfacesIxp
local defineFastFlag = game:DefineFastFlag("LuaAppFixPlayButtonDefaultLaunchSource", false)

local defineFastFlag2 = game:DefineFastFlag("LuaAppHidePlayButtonOptionalTextForDualButtons", false)

local FFlagLuaAppUnifiedPlayButtonSquadMenuDirection = require(parent.SharedFlags).FFlagLuaAppUnifiedPlayButtonSquadMenuDirection

local FFlagLuaAppPlayButtonLoadingDurationTelemetry = require(parent.SharedFlags).FFlagLuaAppPlayButtonLoadingDurationTelemetry
local FFlagLuaAppUpdatePlayButtonText = require(parent.SharedFlags).FFlagLuaAppUpdatePlayButtonText
local FFlagEnableGameJoinEarlyAccess = require(parent.SharedFlags).FFlagEnableGameJoinEarlyAccess
local FFlagLuaAppLogExposurePlayButtonUX = require(parent.SharedFlags).FFlagLuaAppLogExposurePlayButtonUX

local FFlagLuaAppPlayButtonLaunchOnReleaseAfterUnmountForce = require(parent.SharedFlags).FFlagLuaAppPlayButtonLaunchOnReleaseAfterUnmountForce
local FFlagLuaAppLaunchWhenLoadingEdp = require(parent.SharedFlags).FFlagLuaAppLaunchWhenLoadingEdp
local FFlagLuaAppLaunchWhenLoadingForce = require(parent.SharedFlags).FFlagLuaAppLaunchWhenLoadingForce

local FFlagLuaAppMobileEdpPlayButtonPartialUnificationIXP = require(parent.SharedFlags).FFlagLuaAppMobileEdpPlayButtonPartialUnificationIXP
local FIntLuaAppPlayButtonSecondaryButtonGap = require(parent.SharedFlags).FIntLuaAppPlayButtonSecondaryButtonGap
local FFlagLuaAppPlayButtonPrivatePT = require(parent.SharedFlags).FFlagLuaAppPlayButtonPrivatePT

local FFlagLuaAppPlayButtonShowedMaturityRating = require(parent.SharedFlags).FFlagLuaAppPlayButtonShowedMaturityRating

local FStringR20UniverseId = require(GamePlayButton.Flags.FStringR20UniverseId)

local usePlayOnReleaseAfterUnmount = require(script.Parent.usePlayOnReleaseAfterUnmount)

local function fn() end

local function PlayButton(props)
	local ref = React.useRef(false)
	React.useEffect(function()
		ref.current = true
		return function()
			ref.current = false
		end
	end, {})

	local roactService = useRoactService(RoactNetworking)
	local gameProductInfo = useSelector(function(dict)
		if props.universeId then
			return dict[GamesProductInfoReducer.key][props.universeId]
		end
		return nil
	end, tutils.shallowEqual)

	local eventContext
	if FFlagLuaAppPlayButtonLoadingDurationTelemetry then
		eventContext = props.eventContext or "PlayButton"
	end

	local breakpointXOrSmaller = useBreakpointXOrSmaller(Responsive.Keys.Small)

	local playButtonState = usePlayButtonState(
		roactService,
		props.universeId,
		props.fetchDelayInSeconds,
		props.isPlayableWhenLoading,
		if FFlagLuaAppPlayButtonLoadingDurationTelemetry then true else nil,
		if FFlagLuaAppPlayButtonLoadingDurationTelemetry then eventContext else nil,
		if FFlagEnableGameJoinEarlyAccess then props.enableEarlyAccessState else nil
	)
	local playButtonState2 = playButtonState.playButtonState
	local secondaryPlayButtonState = playButtonState.secondaryPlayButtonState
	if secondaryPlayButtonState ~= nil then
		local isUnplayableOther = playButtonState2 == PlayButtonStates.UnplayableOther
		local isUnplayableOther2 = secondaryPlayButtonState == PlayButtonStates.UnplayableOther

		if props.preferSecondaryPlayButton == true or breakpointXOrSmaller and isUnplayableOther then
			playButtonState2 = secondaryPlayButtonState
			secondaryPlayButtonState = nil
		elseif breakpointXOrSmaller and isUnplayableOther2 then
			secondaryPlayButtonState = nil
		end
	end

	local earlyAccessCaption
	local isPendingUnlock
	if FFlagEnableGameJoinEarlyAccess then
		local earlyAccess = playButtonState.earlyAccess
		earlyAccessCaption = useEarlyAccessCaption(earlyAccess)
		isPendingUnlock = if earlyAccess then earlyAccess.isPendingUnlock == true else false
	end

	local shouldLaunchWhenLoading = FFlagLuaAppLaunchWhenLoadingForce
		or FFlagLuaAppLaunchWhenLoadingEdp and props.launchWhenLoading == true

	local onPlayButtonCallback = useOnPlayButtonCallback(
		props.universeId,
		props.referralSource,
		if FFlagLuaAppPlayButtonLoadingDurationTelemetry then eventContext else props.eventContext or "PlayButton",
		nil,
		props.launchSource or defineFastFlag and "UnknownLaunchSource" or "LuaGameCard",
		props.experienceJoinData,
		props.placeId,
		if FFlagLuaAppLaunchWhenLoadingEdp or FFlagLuaAppLaunchWhenLoadingForce then props.launchWhenLoading else nil,
		if FFlagLuaAppPlayButtonShowedMaturityRating then props.hasShownCompleteIarcRating else nil
	)

	local squadButtonMenuDirection
	if FFlagLuaAppUnifiedPlayButtonSquadMenuDirection and props.squadButtonMenuDirection ~= nil then
		squadButtonMenuDirection = props.squadButtonMenuDirection
	else
		squadButtonMenuDirection = MenuDirection.Up
	end

	local onPlaySquadButtonCallback = useOnPlaySquadButtonCallback(
		squadButtonMenuDirection,
		playButtonState2,
		props.referralSource,
		props.universeId
	)

	local shouldLaunchOnReleaseAfterUnmount = FFlagLuaAppPlayButtonLaunchOnReleaseAfterUnmountForce
		or props.launchOnReleaseAfterUnmount == true

	local callback = React.useCallback(
		function(p: string?)
			if p == nil then
				return
			end

			if not shouldLaunchOnReleaseAfterUnmount and not ref.current then
				return
			end

			if props.onActivated then
				props.onActivated()
			end

			if
				props.onPurchaseRequiredCallback
				and (p == PlayButtonStates.PaidAccess or p == PlayButtonStates.FiatPaidAccess)
			then
				props.onPurchaseRequiredCallback()
			else
				onPlayButtonCallback(p, props.reportExperienceLaunched)
			end
		end,
		{
			onPlayButtonCallback,
			props.onPurchaseRequiredCallback,
			props.reportExperienceLaunched,
			props.onActivated,
			shouldLaunchOnReleaseAfterUnmount,
		}
	)

	local callback2 = React.useCallback(function()
		callback(playButtonState2)
	end, { callback, playButtonState2 })

	local callback3 = React.useCallback(function()
		callback(secondaryPlayButtonState)
	end, { callback, secondaryPlayButtonState })

	local playOnReleaseAfterUnmount = usePlayOnReleaseAfterUnmount(callback2)

	local playButtonRef
	if shouldLaunchOnReleaseAfterUnmount and playOnReleaseAfterUnmount then
		playButtonRef = playOnReleaseAfterUnmount.playButtonRef
	end

	local loadingCaptureRef
	if shouldLaunchOnReleaseAfterUnmount and playOnReleaseAfterUnmount then
		loadingCaptureRef = playOnReleaseAfterUnmount.loadingCaptureRef
	end

	local onPlayButtonActivated =
		if shouldLaunchOnReleaseAfterUnmount then playOnReleaseAfterUnmount.onActivated else callback2

	local onPlaySquadButtonActivated = React.useCallback(function(p)
		if not ref.current then
			return
		end
		if props.onActivated then
			props.onActivated()
		end
		onPlaySquadButtonCallback(p)
	end, { onPlaySquadButtonCallback, props.onActivated })

	React.useEffect(function()
		local onRegisterActivation = props.onRegisterActivation
		if onRegisterActivation == nil then
			return
		end
		return onRegisterActivation(onPlayButtonActivated)
	end, { props.onRegisterActivation, onPlayButtonActivated })

	local localized = useLocalization({
		join = "Feature.ExperienceDetails.PlayButtonText.ActionNeeded",
		play = FFlagLuaAppUpdatePlayButtonText and "Feature.ExperienceDetails.PlayButtonText.Play" or nil,
		playDemo = "Feature.ExperienceDetails.PlayButtonText.PlayDemo",
		playtest = FFlagLuaAppPlayButtonPrivatePT and "Feature.ExperienceDetails.PlayButtonText.Playtest" or nil,
		unlock = "Feature.ExperienceDetails.PlayButtonText.Unlock",
		joinWithParty = "Feature.Squads.Action.JoinWithParty",
		unavailable = "Feature.ExperienceDetails.PlayButtonText.Unavailable",
		waitingForParty = "Feature.Squads.Action.WaitingForParty",
		earlyAccess = FFlagEnableGameJoinEarlyAccess and "Feature.VirtualEvents.Label.EarlyAccess" or nil,
	})

	local hasJoinTextPlayableButtonIxp, hasIconPlayButtonIxp, hasPlayButtonLoadingSkeletonIxp
	if FFlagLuaAppUnifyPlayButtonAllSurfacesIxp then
		hasJoinTextPlayableButtonIxp, hasIconPlayButtonIxp, hasPlayButtonLoadingSkeletonIxp = useUserExperiment(
			{ AppUserLayers.PlayButtonUXExposureLayer },
			function(dict)
				local v = dict[AppUserLayers.PlayButtonUXExposureLayer] or {}
				return v.HasJoinTextButton, v.HasIconPlayButton, v.HasPlayButtonLoadingSkeleton
			end,
			true
		)
	end

	if FFlagLuaAppLogExposurePlayButtonUX then
		React.useEffect(function()
			IXPService:LogUserLayerExposure(AppUserLayers.PlayButtonUXExposureLayer)
		end, {})
	end

	local tokens = useTokens()

	if FFlagLuaAppMobileEdpPlayButtonPartialUnificationIXP and props.shouldUseModuleLegacyPlayButtonView then
		local price = gameProductInfo and gameProductInfo.price or 0
		local localizedFiatPrice = gameProductInfo and gameProductInfo.localizedFiatPrice or ""

		if secondaryPlayButtonState ~= nil then
			local udim = UDim2.new(0.5, -FIntLuaAppPlayButtonSecondaryButtonGap / 2, 1, 0)

			return React.createElement("Frame", {
				Size = UDim2.new(props.width or UDim.new(1, 0), UDim.new(1, 0)),
				LayoutOrder = props.LayoutOrder,
				Position = props.Position,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}, {
				Layout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, FIntLuaAppPlayButtonSecondaryButtonGap),
				}),
				PlayButton = React.createElement(LegacyPlayButton, {
					Size = udim,
					LayoutOrder = 1,
					playButtonState = playButtonState2,
					price = price,
					localizedFiatPrice = localizedFiatPrice,
					onPlayButtonActivated = onPlayButtonActivated,
					onPlaySquadButtonActivated = if GetFFlagIsSquadEnabled() then onPlaySquadButtonActivated else nil,
					testId = props.testId,
				}),
				SecondaryPlayButton = React.createElement(LegacyPlayButton, {
					Size = udim,
					LayoutOrder = 2,
					playButtonState = secondaryPlayButtonState,
					price = price,
					localizedFiatPrice = localizedFiatPrice,
					onPlayButtonActivated = callback3 or fn,
					onPlaySquadButtonActivated = if GetFFlagIsSquadEnabled() then onPlaySquadButtonActivated else nil,
					testId = if props.testId then `{props.testId}--secondary` else nil,
				}),
			})
		end

		return React.createElement(LegacyPlayButton, {
			Size = UDim2.new(props.width or UDim.new(1, 0), UDim.new(1, 0)),
			LayoutOrder = props.LayoutOrder,
			playButtonState = playButtonState2,
			price = price,
			localizedFiatPrice = localizedFiatPrice,
			onPlayButtonActivated = onPlayButtonActivated,
			onPlaySquadButtonActivated = if GetFFlagIsSquadEnabled() then onPlaySquadButtonActivated else nil,
			testId = props.testId,
		})
	end

	local v
	if FFlagEnableGameJoinEarlyAccess then
		v = props.enableEarlyAccessPlusTooltip == true
			and breakpointXOrSmaller
			and FStringR20UniverseId ~= ""
			and tostring(props.universeId) == FStringR20UniverseId
	end

	local hideOptionalText = props.hideOptionalText
	if defineFastFlag2 and breakpointXOrSmaller and secondaryPlayButtonState ~= nil then
		hideOptionalText = true
	end

	return React.createElement(PlayButtonGroupView, {
		playButtonState = playButtonState2,
		secondaryPlayButtonState = secondaryPlayButtonState,
		showEarlyAccessTooltip = if FFlagEnableGameJoinEarlyAccess then v else nil,
		earlyAccessCaption = if FFlagEnableGameJoinEarlyAccess then earlyAccessCaption else nil,
		earlyAccessPending = if FFlagEnableGameJoinEarlyAccess then isPendingUnlock else nil,
		gameProductInfo = gameProductInfo,
		localized = localized,
		tokens = tokens,
		hasJoinTextPlayableButtonIxp = hasJoinTextPlayableButtonIxp,
		hasIconPlayButtonIxp = hasIconPlayButtonIxp,
		hasPlayButtonLoadingSkeletonIxp = hasPlayButtonLoadingSkeletonIxp,
		onPlayButtonActivated = onPlayButtonActivated,
		onSecondaryPlayButtonActivated = callback3,
		onPlaySquadButtonActivated = onPlaySquadButtonActivated,
		playButtonCaptureRef = playButtonRef,
		loadingCaptureRef = loadingCaptureRef,
		shouldLaunchWhenLoading = shouldLaunchWhenLoading,
		shouldLaunchOnReleaseAfterUnmount = shouldLaunchOnReleaseAfterUnmount,
		squadButtonMenuDirection = squadButtonMenuDirection,
		playableText = props.playableText,
		fiatText = props.fiatText,
		hidePlayableIcon = props.hidePlayableIcon,
		hideOptionalText = hideOptionalText,
		buttonSize = props.buttonSize,
		width = props.width,
		expandWidthForSecondaryPlayButton = props.expandWidthForSecondaryPlayButton,
		fillBehavior = props.fillBehavior,
		useUIBloxButton = props.useUIBloxButton,
		hideIfUnplayable = props.hideIfUnplayable,
		hideIfLoading = props.hideIfLoading,
		LayoutOrder = props.LayoutOrder,
		Position = props.Position,
		tag = props.tag,
		testId = props.testId,
	})
end

return React.memo(PlayButton)