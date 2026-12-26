local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local FFlagCapturesInExpUseMomentsCreation = require(Package.Flags.FFlagCapturesInExpUseMomentsCreation)

if FFlagCapturesInExpUseMomentsCreation then
	local MomentsCommon = require(parent.MomentsCommon)
	local _MomentsTypes = require(parent.MomentsTypes)
	local React = require(parent.React)
	local Responsive = require(parent.Responsive)
	local RoactUtils = require(parent.RoactUtils)
	local Signals = require(parent.Signals)
	local CoreGui = game:GetService("CoreGui")

	local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
	local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
	local useStore = RoactUtils.Hooks.RoactRodux.useStore
	local usePreferredInput = Responsive.usePreferredInput

	local Constants = require(Package.Constants)

	local FFlagCapturesInExpMomentsCreationPortrait = require(Package.Flags.FFlagCapturesInExpMomentsCreationPortrait)
	local FFlagCapturesInExpStickersAndVoice = require(Package.Flags.FFlagCapturesInExpStickersAndVoice)
	local isCompactTouchInPortrait = require(Package.Utils.isCompactTouchInPortrait)
	local MomentsCreationFlowClosed = require(Package.Actions.MomentsCreationFlowClosed)
	local useAnalytics = require(Package.Analytics.useAnalytics)
	local usePortraitOrientationWhileOpen = require(Package.Hooks.usePortraitOrientationWhileOpen)

	local eventNames = MomentsCommon.Analytics.EventNames

	local set = {
		[eventNames.EditingFlowNextButtonPressed] = true,
		[eventNames.EditingFlowReturnButtonPressed] = true,
	}

	local function isTextFiltered(_: string): boolean
		return false
	end

	local function MomentsCreationScreen(props)
		local MomentsCreation = require(parent.MomentsCreation)
		local CreateMoment = require(Package.Thunks.CreateMoment)
		local creationFlowScreen = MomentsCreation.CreationFlowScreen
		local getCreationFlowStore = MomentsCreation.Stores.GetCreationFlowStore

		local state, setState = React.useState(function()
			return getCreationFlowStore(false).getSelectedCapture(false)
		end)
		React.useEffect(function()
			return Signals.createEffect(function(p)
				setState(getCreationFlowStore(p).getSelectedCapture(p))
			end)
		end, { getCreationFlowStore })
		local flag = state == props.expectedCapture

		if FFlagCapturesInExpMomentsCreationPortrait then
			local store = useStore()

			local preferredInput = usePreferredInput()

			local result = React.useState(function()
				return isCompactTouchInPortrait(preferredInput, store:getState().ScreenSize)
			end)

			usePortraitOrientationWhileOpen(flag and result)
		end

		local dispatch = useDispatch()
		local fireEvent = useAnalytics().fireEvent
		local creationSessionId = useSelector(function(byRoduxKey)
			return byRoduxKey[Constants.RoduxKey].MomentsCreationFlow.SessionId
		end)

		local registerAnalyticsListener = MomentsCreation.registerAnalyticsListener

		React.useLayoutEffect(function()
			return registerAnalyticsListener(function(key: string, options)
				local clone = table.clone(options or {})
				clone.creationSessionId = creationSessionId
				if set[key] then
					clone.editFlowState = getCreationFlowStore(false).getStep(false)
				end
				fireEvent("XExp" .. key, clone)
			end)
		end, { getCreationFlowStore, fireEvent, registerAnalyticsListener, creationSessionId })

		local exitCreationFlow = React.useCallback(function()
			dispatch(MomentsCreationFlowClosed())
		end, { dispatch })

		local createMoment = React.useCallback(
			function(p, p2, p3: string, p4: string?, _: number?, flag: boolean?)
				dispatch(CreateMoment(p, p2, p3, p4, nil, flag))
			end,
			{ dispatch, CreateMoment }
		)

		local host = React.useMemo(function()
			return {
				createMoment = createMoment,
				disableDrafts = true,

				disableExperimentExposure = not FFlagCapturesInExpStickersAndVoice,
				exitCreationFlow = exitCreationFlow,
				isTextFiltered = isTextFiltered,
				publishDebounceSeconds = 0.5,

				toolKinds = if FFlagCapturesInExpStickersAndVoice then nil else { "trim", "music", "text" },

				excludeToolKinds = { "reframe" },
				ttsAudioParent = if FFlagCapturesInExpStickersAndVoice then CoreGui else nil,
			}
		end, { createMoment, exitCreationFlow })

		React.useEffect(function()
			if not flag then
				if FFlagCapturesInExpStickersAndVoice then
					MomentsCreation.resetCreationFlow(MomentsCreation.Enums.CreationFlowState.Preview)
				end
				dispatch(MomentsCreationFlowClosed())
			end
		end, { flag, dispatch, MomentsCreation })

		if not flag then
			return nil
		end

		return React.createElement(creationFlowScreen, {
			excludeGallery = true,
			host = host,
		})
	end

	local function MomentsCreationFlowScreen()
		local result = useSelector(function(byRoduxKey)
			return byRoduxKey[Constants.RoduxKey].MomentsCreationFlow.IsOpen
		end)
		local expectedCapture = useSelector(function(byRoduxKey)
			return byRoduxKey[Constants.RoduxKey].MomentsCreationFlow.Capture
		end)

		if not result or expectedCapture == nil then
			return nil
		end

		return React.createElement(MomentsCreationScreen, { expectedCapture = expectedCapture })
	end

	return MomentsCreationFlowScreen
end

local Cryo = require(parent.Cryo)
local Dash = require(parent.Dash)
local Localization = require(parent.Localization)
local MomentsCreationFlow = require(parent.MomentsCreationFlow)
local MomentsTypes = require(parent.MomentsTypes)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useLocalization = Localization.Hooks.useLocalization
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local CreateMoment = require(Package.Thunks.CreateMoment)

local Constants = require(Package.Constants)
local MomentsCreationFlowClosed = require(Package.Actions.MomentsCreationFlowClosed)
local useAnalytics = require(Package.Analytics.useAnalytics)

local CreationFlowContextProvider = MomentsCreationFlow.CreationFlowContextProvider
local CreationFlowLocalization = MomentsCreationFlow.CreationFlowLocalization
local CreationFlowScreen = MomentsCreationFlow.CreationFlowScreen

local v = {
	[CreationFlowLocalization.CommunityStandardsText] = "Feature.Moments.Description.CommunityStandards",
	[CreationFlowLocalization.CreationTooltip] = "Feature.Moments.Tooltip.Creation",
	[CreationFlowLocalization.EditingCtaMusic] = "Feature.Moments.Action.AddMusic",
	[CreationFlowLocalization.EditingCtaTextOverlay] = "Feature.Moments.Action.AddText",
	[CreationFlowLocalization.EditingCtaTrimming] = "Feature.Moments.Action.TrimVideo",
	[CreationFlowLocalization.GeneralAllChipLabel] = "Feature.Moments.Label.All",
	[CreationFlowLocalization.GeneralCtaBack] = "Feature.Moments.Action.Back",
	[CreationFlowLocalization.GeneralCtaCancel] = "Feature.Moments.Action.Cancel",
	[CreationFlowLocalization.GeneralCtaDone] = "Feature.Moments.Action.Done",
	[CreationFlowLocalization.GeneralCtaLeave] = "Feature.Moments.Action.Leave",
	[CreationFlowLocalization.GeneralCtaOk] = "Feature.Moments.Action.Ok",
	[CreationFlowLocalization.GeneralCtaShowMore] = "Feature.Moments.Action.ShowMore",
	[CreationFlowLocalization.GeneralEmptyStateText] = "Feature.Moments.Description.NothingHereYet",
	[CreationFlowLocalization.GeneralPhotosChipLabel] = "Feature.Moments.Label.Photos",
	[CreationFlowLocalization.GeneralSearchPlaceholder] = "Feature.Moments.Label.Search",
	[CreationFlowLocalization.GeneralVideosChipLabel] = "Feature.Moments.Label.Videos",
	[CreationFlowLocalization.LeaveMomentCreationBody] = "Feature.Moments.Description.LeaveMomentsCreation",
	[CreationFlowLocalization.LeaveMomentCreationTitle] = "Feature.Moments.Title.LeaveMomentCreation",
	[CreationFlowLocalization.MusicNoResults] = "Feature.Moments.Description.NoMusicResults",
	[CreationFlowLocalization.PostRemovedTitle] = "Feature.Moments.Title.MomentRemoved",
	[CreationFlowLocalization.PublishingCtaContinue] = "Feature.Moments.Action.Continue",
	[CreationFlowLocalization.PublishingCtaPrimary] = "Feature.Moments.Action.Post",
	[CreationFlowLocalization.PublishingCtaReturn] = "Feature.Moments.Action.Back",
	[CreationFlowLocalization.PublishingCtaSecondary] = "Feature.Moments.Action.Back",
	[CreationFlowLocalization.PublishingDescription] = "Feature.Moments.Description.PublishMoment",
	[CreationFlowLocalization.StayFriendlyModeration] = "Feature.Moments.Description.StayFriendly",
}

local function MomentsCreationFlowScreen()
	local analytics = useAnalytics()
	local dispatch = useDispatch()

	local localization = useLocalization(v)

	local result = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].MomentsCreationFlow.IsOpen
	end)

	local result2 = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].MomentsCreationFlow.Capture
	end)

	local creationSessionId = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].MomentsCreationFlow.SessionId
	end)

	local exitCreationFlow = React.useCallback(function()
		dispatch(MomentsCreationFlowClosed())
	end, { dispatch })

	local getLocalization = React.useCallback(function(key)
		return localization[key] or nil
	end, { localization })

	local createMoment = React.useCallback(
		function(p, p2, p3)
			dispatch(CreateMoment(p, p2, p3))
		end,
		{ dispatch }
	)

	if not result or not result2 then
		return nil
	end

	local value = {
		capturesPagesIsFinished = function(): boolean
			return true
		end,
		createMoment = createMoment,
		fetchAdditionalCaptures = Dash.noop,
		fetchInitialCaptures = Dash.noop,
		fireEvent = function(text: string, options)
			analytics.fireEvent(
				"XExp" .. text,
				Cryo.Dictionary.join(options or {}, { creationSessionId = creationSessionId })
			)
		end,
		getLocalization = getLocalization,
		getUserConfiguration = Dash.noop,
		isTextFiltered = function(): boolean
			return false
		end,
		setScreenOrientation = Dash.noop,
	}

	return React.createElement(CreationFlowContextProvider, {
		captures = { result2 },
		exitCreationFlow = exitCreationFlow,
		value = value,
	}, {
		Screen = React.createElement(CreationFlowScreen, { excludeGallery = true }),
	})
end

return MomentsCreationFlowScreen