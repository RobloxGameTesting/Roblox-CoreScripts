local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local InExperienceLocales = require(parent.InExperienceLocales)
local Responsive = require(parent.Responsive)
local useDeviceInsets = Responsive.useDeviceInsets
local usePreferredInput = Responsive.usePreferredInput
local getBuilderIconForKeycode = Foundation.Utility.getBuilderIconForKeycode

local TiltLoadingScreenContent = require(script.Parent.TiltLoadingScreenContent)
local useExperienceLoadingLifecycle = require(script.Parent.Hooks.useExperienceLoadingLifecycle)
local useDeferredLoadingLifecycle = require(script.Parent.Hooks.useDeferredLoadingLifecycle)
local Constants = require(script.Parent.Constants)
local tiltLoadingScreenEnabled = require(script.Parent.isTiltLoadingScreenEnabled)()
local FFlagIncreaseLoadingScreenOrder = require(parent.SharedFlags).FFlagIncreaseLoadingScreenOrder
local FFlagTiltLoadingScreenConsoleHints = require(parent.SharedFlags).FFlagTiltLoadingScreenConsoleHints
local FFlagTiltLoadingScreenEnterExitHold = require(parent.SharedFlags).FFlagTiltLoadingScreenEnterExitHold
local FFlagTiltLoadingScreenDismissOnLoaded = require(parent.SharedFlags).FFlagTiltLoadingScreenDismissOnLoaded
local FFlagTiltLoadingScreenDelayCancelButton = require(ProgressLoading.Flags.FFlagTiltLoadingScreenDelayCancelButton)

local FIntTiltLoadingScreenCancelButtonDelaySeconds = require(ProgressLoading.Flags.FIntTiltLoadingScreenCancelButtonDelaySeconds)
local FFlagLoadingScreenRatingBadge = require(parent.SharedFlags).FFlagLoadingScreenRatingBadge
local isPioneerLaunch = require(parent.PioneerUtils).isPioneerLaunch

local ContextActionService = game:GetService("ContextActionService")
local LocalizationService = game:GetService("LocalizationService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local Types = require(script.Parent.Types)
local RatingDisplayTypes = require(ProgressLoading.RatingDisplay.RatingDisplayTypes)

local function abortRatingDisplay(ref) -- 2 equivalent calls inferred from this helper
	local current = if ref then ref.current else nil
	if current then
		current.controller.abort()
	end
end

local function TiltLoadingScreenContainer(props)
	if not tiltLoadingScreenEnabled then
		return nil
	end

	local onTopOfCoreBlur = props.deferredJoin ~= nil
	local experienceLoadingLifecycle = useExperienceLoadingLifecycle(
		not onTopOfCoreBlur,
		props.milestones,
		props.onDismissComplete,
		if FFlagLoadingScreenRatingBadge then props.ratingDisplay else nil
	)
	local deferredLoadingLifecycle, v = useDeferredLoadingLifecycle(
		onTopOfCoreBlur,
		if props.deferredJoin then props.deferredJoin.assetService else nil,
		props.onCancel,
		if props.deferredJoin then props.deferredJoin.universeId else nil
	)
	local reducedMotion = UserGameSettings.ReducedMotion
	local ref = React.useRef(props.onCancel)
	ref.current = if onTopOfCoreBlur then v else props.onCancel
	local ref2 = if FFlagLoadingScreenRatingBadge then React.useRef(props.ratingDisplay) else nil
	if ref2 then
		ref2.current = props.ratingDisplay
	end
	local preferredInput = if FFlagTiltLoadingScreenConsoleHints then usePreferredInput() else nil
	local isDirectional = FFlagTiltLoadingScreenConsoleHints and preferredInput == Responsive.Input.Directional
	local builderIcon = if isDirectional then getBuilderIconForKeycode(Enum.KeyCode.ButtonB) else nil
	local safeAreaInsets = useDeviceInsets()
	local localization = React.useMemo(function()
		return InExperienceLocales.Localization.new(LocalizationService.RobloxLocaleId)
	end, {})

	local flag = true
	if FFlagTiltLoadingScreenDismissOnLoaded and not experienceLoadingLifecycle.isVisible then
		flag = false
	end
	React.useEffect(function()
		if not flag then
			return
		end
		if isPioneerLaunch() then
			return
		end
		local contextActionService = props.contextActionService or ContextActionService
		local flag2 = false
		contextActionService:BindCoreAction(
			"CancelGameLoad",
			function(_, userInputState)
				if userInputState == Enum.UserInputState.Begin then
					flag2 = true
				elseif userInputState == Enum.UserInputState.End and flag2 then
					flag2 = false
					if FFlagLoadingScreenRatingBadge then
						abortRatingDisplay(ref2) -- inferred equivalent call
					end
					if ref.current then
						ref.current(false, true)
					end
				end
			end,
			false,
			Enum.KeyCode.ButtonB
		)

		return function()
			contextActionService:UnbindCoreAction("CancelGameLoad")
		end
	end, { props.contextActionService, flag })
	local state = false
	if FFlagTiltLoadingScreenDelayCancelButton then
		local setState
		state, setState = React.useState(false)
		React.useEffect(function()
			local thread = task.delay(FIntTiltLoadingScreenCancelButtonDelaySeconds, setState, true)
			return function()
				task.cancel(thread)
			end
		end, {})
	end
	local preferences = React.useMemo(function()
		return { reducedMotion = reducedMotion }
	end, { reducedMotion })
	local onCancel = React.useCallback(function()
		if FFlagLoadingScreenRatingBadge then
			abortRatingDisplay(ref2) -- inferred equivalent call
		end
		if ref.current then
			ref.current(true)
		end
	end, {})

	if not experienceLoadingLifecycle.isVisible then
		return nil
	end

	local displayOrder
	if props.deferredJoin then
		displayOrder = props.deferredJoin.displayOrder
	elseif FFlagIncreaseLoadingScreenOrder then
		displayOrder = Constants.DISPLAY_ORDER + 1
	else
		displayOrder = Constants.DISPLAY_ORDER
	end

	return React.createElement("ScreenGui", {
		DisplayOrder = displayOrder,
		OnTopOfCoreBlur = onTopOfCoreBlur,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.None,
		ClipToDeviceSafeArea = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, {
		Foundation = React.createElement(Foundation.FoundationProvider, {
			colorMode = Foundation.Enums.ColorMode.Dark,
			preferences = preferences,
		}, {
			Localization = React.createElement(Localization.LocalizationProvider, {
				localization = localization,
			}, {
				View = React.createElement(TiltLoadingScreenContent, {
					placeId = props.placeId,
					destinationUniverseId = if props.deferredJoin then props.deferredJoin.universeId else nil,
					getJoiningUniverseId = props.getJoiningUniverseId,
					milestones =
						if onTopOfCoreBlur then deferredLoadingLifecycle else experienceLoadingLifecycle.milestones,
					reducedMotion = reducedMotion,
					isDismissing = experienceLoadingLifecycle.isDismissing,
					onEnterComplete = if not onTopOfCoreBlur and FFlagTiltLoadingScreenEnterExitHold
						then experienceLoadingLifecycle.onEnterComplete
						else nil,

					isDirectionalInput = isDirectional,
					gamepadCancelIcon = builderIcon,
					showCancelButton = if FFlagTiltLoadingScreenDelayCancelButton then state else nil,
					chromeReveal = experienceLoadingLifecycle.chromeReveal,
					onCancel = onCancel,
					safeAreaInsets = safeAreaInsets,
					ratingDisplay = if FFlagLoadingScreenRatingBadge then props.ratingDisplay else nil,
				}),
			}),
		}),
	})
end

return TiltLoadingScreenContainer