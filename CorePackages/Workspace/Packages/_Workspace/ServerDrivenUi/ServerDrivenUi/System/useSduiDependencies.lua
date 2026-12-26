local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local React = require(parent.React)
local LinkingProtocol = require(parent.LinkingProtocol).LinkingProtocol
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local Localization = require(parent.Localization)
local LocalizationRoactContext = Localization.LocalizationRoactContext
local useNavigation = require(parent.Navigation).useNavigation
local Foundation = require(parent.Foundation)
local useCursor = Foundation.Hooks.useCursor
local feedbackManagerInjectionContext = require(parent.UIBlox).Core.Control.FeedbackManagerInjectionContext

local RobloxAppHooks = require(parent.RobloxAppHooks)
local useRoactService = RobloxAppHooks.useRoactService
local RoactServiceTags = require(parent.RoactServiceTags)
local AppEventIngestService = RoactServiceTags.AppEventIngestService
local AppSessionService = RoactServiceTags.AppSessionService
local RoactAnalyticsCommonGameEvents = RoactServiceTags.RoactAnalyticsCommonGameEvents
local RoactAnalytics = RoactServiceTags.RoactAnalytics
local RoactNetworking = RoactServiceTags.RoactNetworking

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiLogger = SduiCoreSystem.SduiLogger

local FFlagLuaAppSduiGameTileFeedback = require(parent.SharedFlags).FFlagLuaAppSduiGameTileFeedback

local function useSduiDependencies(instrumentation)
	local dispatch = useDispatch()
	local current = useNavigation()
	local appAnalytics = useRoactService(RoactAnalytics)
	local gameAnalytics = useRoactService(RoactAnalyticsCommonGameEvents)
	local eventIngest = useRoactService(AppEventIngestService)
	local sessionService = useRoactService(AppSessionService)

	local ref = React.useRef(current)
	ref.current = current
	local getNavigation = React.useCallback(function()
		return ref.current
	end, { ref })

	local networking = useRoactService(RoactNetworking)
	local localizationRoact = React.useContext(LocalizationRoactContext)
	local tileCursor = useCursor(Foundation.Enums.CursorType.RoundedRect)
	local cursors = React.useMemo(function()
		return { tileCursor = tileCursor }
	end, { tileCursor })

	local callback
	if FFlagLuaAppSduiGameTileFeedback then
		local feedbackManagerInjection = React.useContext(feedbackManagerInjectionContext)
		local ref2 = React.useRef(feedbackManagerInjection)
		ref2.current = feedbackManagerInjection

		callback = React.useCallback(
			function(p: string, p2, p3: string?, p4)
				return ref2.current(p, p2, p3, p4)
			end,
			{ ref2 }
		)
	end

	local result = React.useMemo(
		function()
			return {
				dispatch = dispatch,
				getNavigation = getNavigation,
				appAnalytics = appAnalytics,
				gameAnalytics = gameAnalytics,
				eventIngest = eventIngest,
				sessionService = sessionService,
				linkingProtocol = LinkingProtocol.default,
				logger = SduiLogger,
				cursors = cursors,
				instrumentation = instrumentation,
				localization = localizationRoact,
				networking = networking,
				triggerFeedback = if FFlagLuaAppSduiGameTileFeedback then callback else nil,
			}
		end,
		{
			dispatch,
			getNavigation,
			appAnalytics,
			gameAnalytics,
			eventIngest,
			instrumentation,
			sessionService,
			localizationRoact,
			networking,
			cursors,
			if FFlagLuaAppSduiGameTileFeedback then callback else nil,
		}
	)

	return result
end

return useSduiDependencies