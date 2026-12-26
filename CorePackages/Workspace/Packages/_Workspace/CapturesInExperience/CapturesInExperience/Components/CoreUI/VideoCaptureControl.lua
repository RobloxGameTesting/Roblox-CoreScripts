local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local RoactUtils = require(parent.RoactUtils)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)

local Icon = Foundation.Icon
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local PopoverAlign = Foundation.Enums.PopoverAlign
local Tooltip = Foundation.Tooltip
local View = Foundation.View

local RadialProgressBar = require(Package.Components.CoreUI.RadialProgressBar)

local canCreateMoments = require(Package.Utils.canCreateMoments)
local captureGenerations = require(Package.Utils.captureGenerations)
local CheckMomentsEligibility = require(Package.Thunks.CheckMomentsEligibility)
local Constants = require(Package.Constants)
local EventNames = require(Package.Analytics.EventNames)
local StartVideoCapture = require(Package.Thunks.StartVideoCapture)
local StopVideoCapture = require(Package.Thunks.StopVideoCapture)
local isEligibleForMoments = require(Package.Utils.isEligibleForMoments)
local logCaptureEndLayerExposure = require(Package.Utils.logCaptureEndLayerExposure)
local LogCaptureEndExposureWhenEligible = require(Package.Thunks.LogCaptureEndExposureWhenEligible)

local useAnalytics = require(Package.Analytics.useAnalytics)
local useCallback = React.useCallback
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useEffect = React.useEffect
local useLocalization = Localization.Hooks.useLocalization
local useRef = React.useRef
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useTokens = Foundation.Hooks.useTokens

local CaptureTriggerType = require(Package.Enums.CaptureTriggerType)

local duration = game:DefineFastInt("MaxVideoCaptureDurationSeconds", 30)
local FFlagCapturesControlsGalleryButton = require(Package.Flags.FFlagCapturesControlsGalleryButton)
local FFlagCapturesControlsUseBuilderIcons = require(Package.Flags.FFlagCapturesControlsUseBuilderIcons)
local FFlagMomentsCaptureEndIxpEnabled = require(Package.Flags.FFlagMomentsCaptureEndIxpEnabled)

local FFlagCapturesInExpLazyMomentsEligibility = require(Package.Flags.FFlagCapturesInExpLazyMomentsEligibility)

local FIntMomentsInExperienceMinCaptureSeconds = require(Package.Flags.FIntMomentsInExperienceMinCaptureSeconds)

local tag = FFlagCapturesControlsGalleryButton and "size-1000-1000" or "size-1200-1200"
local frameVideoCamera =
	if FFlagCapturesControlsUseBuilderIcons then IconName.FrameVideoCamera else "icons/controls/screenRecord_alt"

local large = if FFlagCapturesControlsUseBuilderIcons then IconSize.Large else nil

local function VideoCaptureControl(p)
	local analytics = useAnalytics()
	local dispatch = useDispatch()
	local localization = useLocalization({
		captureVideo = "Feature.Captures.Title.CaptureVideoTooltip",
		videoCaptureInProgressTitle = "Feature.Captures.Title.VideoCaptureInProgressTooltip",
	})
	local tokens = useTokens()

	local result = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].IsVideoCaptureActive.status
	end)

	local result2 = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].IsVideoCaptureActive.triggerType
	end)

	local v = if FFlagMomentsCaptureEndIxpEnabled
		then useSelector(function(byRoduxKey)
			return byRoduxKey[Constants.RoduxKey].MomentsEligibility
		end)
		else nil

	local ref = if FFlagMomentsCaptureEndIxpEnabled then useRef(nil) else nil

	if FFlagMomentsCaptureEndIxpEnabled then
		useEffect(function()
			ref.current = if result then os.clock() else nil
		end, { result })
	end

	local function shouldLogCaptureEndExposure() -- 2 equivalent calls inferred from this helper
		local current = ref.current

		return isEligibleForMoments(v)
			and current ~= nil
			and os.clock() - current >= FIntMomentsInExperienceMinCaptureSeconds
	end

	local function isLongEnoughForMoment(): boolean -- 2 equivalent calls inferred from this helper
		local current = ref.current
		return current ~= nil and os.clock() - current >= FIntMomentsInExperienceMinCaptureSeconds
	end

	local v2 = if FFlagMomentsCaptureEndIxpEnabled then { result, result2, v } else { result }

	local callback = useCallback(function()
		if not result then
			return
		end

		analytics.fireEvent(EventNames.CapturesEntrypointVideoDeactivatedAutomatically)

		local result3
		if FFlagCapturesInExpLazyMomentsEligibility then
			result3 = captureGenerations.endRecording()
		end

		dispatch(StopVideoCapture())

		if FFlagCapturesInExpLazyMomentsEligibility then
			if
				FFlagMomentsCaptureEndIxpEnabled
				and result2 == CaptureTriggerType.UserCapture
				and isLongEnoughForMoment() -- inferred equivalent call
			then
				dispatch(LogCaptureEndExposureWhenEligible(result3))
			end
		elseif
			FFlagMomentsCaptureEndIxpEnabled
			and result2 == CaptureTriggerType.UserCapture
			and shouldLogCaptureEndExposure() -- inferred equivalent call
		then
			logCaptureEndLayerExposure()
		end
	end, v2)

	local progress, fn = ReactOtter.useAnimatedBinding(0, callback)

	useEffect(function()
		if result then
			fn(ReactOtter.ease(1, {
				duration = duration,
				easingStyle = Enum.EasingStyle.Linear,
			}))
		else
			fn(ReactOtter.instant(0))
		end
	end, { fn, result })

	local onActivated = useCallback(function()
		if result then
			return
		end

		analytics.fireEvent(EventNames.CapturesEntrypointVideoActivated)

		if FFlagCapturesInExpLazyMomentsEligibility then
			captureGenerations.startRecording()

			if canCreateMoments() then
				dispatch(CheckMomentsEligibility(game.GameId))
			end
		end

		dispatch(StartVideoCapture())
	end, { result })

	local v3 = if FFlagMomentsCaptureEndIxpEnabled then { result, v } else { result }

	local onActivated2 = useCallback(function()
		if not result then
			return
		end

		analytics.fireEvent(EventNames.CapturesEntrypointVideoDeactivated)

		local result3
		if FFlagCapturesInExpLazyMomentsEligibility then
			result3 = captureGenerations.endRecording()
		end

		dispatch(StopVideoCapture())

		if FFlagCapturesInExpLazyMomentsEligibility then
			if FFlagMomentsCaptureEndIxpEnabled and isLongEnoughForMoment() then -- inferred equivalent call
				dispatch(LogCaptureEndExposureWhenEligible(result3))
			end
		elseif FFlagMomentsCaptureEndIxpEnabled and shouldLogCaptureEndExposure() then -- inferred equivalent call
			logCaptureEndLayerExposure()
		end
	end, v3)

	return React.createElement(React.Fragment, nil, {
		VideoCaptureStartCTA = if not result
			then React.createElement(View, {
				LayoutOrder = p.layoutOrder,
				onActivated = onActivated,
				tag = {
					[tag] = true,
					["anchor-center-center auto-xy clip position-center-center radius-circle"] = true,
				},
			}, {
				StartIconWithTooltip = React.createElement(
					Tooltip,
					{
						align = PopoverAlign.Center,
						side = p.popoverSide,
						title = localization.captureVideo,
					},
					React.createElement(View, { tag = tag }, {
						Icon = React.createElement(Icon, {
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromScale(0.5, 0.5),
							name = frameVideoCamera,
							size = large,
							style = tokens.Color.Content.Emphasis,
						}),
					})
				),
			})
			else nil,

		VideoCaptureDisabledStartCTA = if result and result2 == CaptureTriggerType.LegacyCapture
			then React.createElement(View, {
				LayoutOrder = p.layoutOrder,
				tag = "anchor-center-center auto-xy clip position-center-center radius-circle",
			}, {
				StartIconWithTooltip = React.createElement(
					Tooltip,
					{
						align = PopoverAlign.Center,
						side = p.popoverSide,
						title = localization.videoCaptureInProgressTitle,
					},
					React.createElement(Icon, {
						name = frameVideoCamera,
						size = large,
						style = tokens.Color.Content.Muted,
					})
				),
			})
			else nil,

		VideoCaptureActiveView = if result and (result2 == CaptureTriggerType.UserCapture or result2 == CaptureTriggerType.DeveloperCapture)
			then React.createElement(View, {
				LayoutOrder = p.layoutOrder,
				tag = "anchor-center-center clip position-center-center radius-circle size-900-900 padding-xxsmall",
			}, {
				VideoCaptureStopCTA = if result2 == CaptureTriggerType.UserCapture
					then React.createElement(View, {
						tag = "anchor-center-center bg-over-media-300 col flex-evenly position-center-center size-700-700 radius-circle",
						onActivated = onActivated2,
					}, {
						VideoCaptureStopIcon = React.createElement(Icon, {
							name = "icons/controls/mediaStop_small",
							size = Foundation.Enums.IconSize.Small,
							style = tokens.Color.System.Alert,
						}),
					})
					else nil,

				VideoCaptureActiveIndicator = if result2 == CaptureTriggerType.DeveloperCapture
					then React.createElement(
						View,
						{
							tag = "anchor-center-center col flex-evenly position-center-center size-700-700 radius-circle",
						},
						{
							VideoCaptureIndicatorIcon = React.createElement(View, {
								tag = "anchor-center-center bg-alert position-center-center size-300-300 radius-circle",
							}),
						}
					)
					else nil,

				ProgressBar = React.createElement(RadialProgressBar, { progress = progress }),
			})
			else nil,
	})
end

return VideoCaptureControl