local CorePackages = game:GetService("CorePackages")

local EventIngestService = game:GetService("EventIngestService")
local HttpService = game:GetService("HttpService")
local SessionService = game:GetService("SessionService")

local React = require(CorePackages.Packages.React)
local Foundation = require(CorePackages.Packages.Foundation)
local Signals = require(CorePackages.Packages.Signals)
local Analytics = require(CorePackages.Workspace.Packages.Analytics).Analytics
local eventIngest = require(CorePackages.Workspace.Packages.Analytics).AnalyticsReporters.EventIngest
local requestInternalWrapper = require(CorePackages.Workspace.Packages.Http).NetworkLayers.requestInternalWrapper
local LinkingProtocol = require(CorePackages.Workspace.Packages.LinkingProtocol).LinkingProtocol
local LocalizationRoactContext = require(CorePackages.Workspace.Packages.Localization).LocalizationRoactContext
local serviceProvider = require(CorePackages.Workspace.Packages.RoactServices).RoactServices.ServiceProvider
local RoactServiceTags = require(CorePackages.Workspace.Packages.RoactServiceTags)
local StoreContext = require(CorePackages.Packages.RoactRodux).StoreContext

local feedbackManagerInjectionContext = require(CorePackages.Packages.UIBlox).Core.Control.FeedbackManagerInjectionContext
local GetAppPolicyStore = require(CorePackages.Workspace.Packages.UniversalAppPolicy).GetAppPolicyStore

local SduiCoreSystem = require(CorePackages.Workspace.Packages.SduiCoreSystem)
local SduiInstrumentation = SduiCoreSystem.SduiInstrumentation
local SduiLogger = SduiCoreSystem.SduiLogger

local services

local function getServices()
	if services == nil then
		services = {
			appAnalytics = Analytics.new(),
			eventIngest = eventIngest.new(EventIngestService),
			networking = requestInternalWrapper(HttpService),
			sessionService = SessionService,
		}
	end
	return services
end

local function reportRoduxUnavailable(p)
	SduiLogger.reportError(SduiCoreSystem.SduiErrors.SduiErrorType.RoduxUnavailable, {
		message = "Dispatched without a Rodux store",
		name = if typeof(p) == "table" then p.type else typeof(p),
	}, "unknown")
end

local function createUnavailableDependency(unavailable, p: string)
	return setmetatable({}, {
		__index = function(self, key)
			return function()
				SduiLogger.reportError(unavailable, {
					message = `{p} is unavailable in experience`,
					name = tostring(key),
				}, "unknown")
				return nil
			end
		end,
	})
end

local unavailableDependency = createUnavailableDependency(
	SduiCoreSystem.SduiErrors.SduiErrorType.NavigationUnavailable,
	"Navigation"
)

local unavailableDependency2 = createUnavailableDependency(
	SduiCoreSystem.SduiErrors.SduiErrorType.GameAnalyticsUnavailable,
	"GameAnalytics"
)

local function getNavigation()
	return unavailableDependency
end

local function useTriggerFeedback()
	local feedbackManagerInjection = React.useContext(feedbackManagerInjectionContext)
	local ref = React.useRef(feedbackManagerInjection)
	ref.current = feedbackManagerInjection
	return React.useCallback(
		function(p: string, p2, p3: string?, p4)
			return ref.current(p, p2, p3, p4)
		end,
		{ ref }
	)
end

local function useGlobalDependencies()
	local sduiInstrumentation = React.useMemo(function()
		return SduiInstrumentation.new()
	end, {})
	local localizationRoact = React.useContext(LocalizationRoactContext)
	local tileCursor = Foundation.Hooks.useCursor(Foundation.Enums.CursorType.RoundedRect)
	local triggerFeedback = useTriggerFeedback()

	return React.useMemo(function()
		local services = getServices()
		return {
			dispatch = reportRoduxUnavailable,
			getNavigation = getNavigation,
			appAnalytics = services.appAnalytics,
			gameAnalytics = unavailableDependency2,
			eventIngest = services.eventIngest,
			sessionService = services.sessionService,
			linkingProtocol = LinkingProtocol.default,
			logger = SduiLogger,
			cursors = { tileCursor = tileCursor },
			instrumentation = sduiInstrumentation,
			localization = localizationRoact,
			networking = services.networking,
			triggerFeedback = triggerFeedback,
		}
	end, { sduiInstrumentation, localizationRoact, tileCursor, triggerFeedback })
end

local function useScopedDependencies()
	local store = React.useContext(StoreContext)
	local dispatch = React.useCallback(function(p)
		if store then
			store:dispatch(p)
			return
		end
		reportRoduxUnavailable(p)
	end, { store })

	return React.useMemo(function()
		return { dispatch = dispatch }
	end, { dispatch })
end

local function SduiInExperienceHost(props)
	local dependencies = useGlobalDependencies()
	local scopedDependencies = useScopedDependencies()

	local state, setState = React.useState(false)
	React.useLayoutEffect(function()
		local sduiServiceDependenciesStore = SduiCoreSystem.getSduiServiceDependenciesStore()
		sduiServiceDependenciesStore.setDependencies(dependencies)
		local result = sduiServiceDependenciesStore.setScopedDependencies(props.surfaceKey, scopedDependencies)
		setState(true)
		return result
	end, { dependencies, scopedDependencies, props.surfaceKey })

	local tokens = Foundation.Hooks.useTokens()
	React.useEffect(function()
		SduiCoreSystem.getSduiTokensStore().setTokens(tokens)
	end, { tokens })

	React.useEffect(function()
		local getAppPolicy = GetAppPolicyStore(false).getAppPolicy
		return Signals.createEffect(function(p)
			SduiCoreSystem.getSduiPolicyStore().setAppPolicy(getAppPolicy(p))
		end)
	end, {})

	if not state then
		return nil
	end
	local services = getServices()

	return React.createElement(serviceProvider, {
		services = {
			[RoactServiceTags.RoactNetworking] = services.networking,
			[RoactServiceTags.AppEventIngestService] = services.eventIngest,
			[RoactServiceTags.RoactAnalytics] = services.appAnalytics,
			[RoactServiceTags.AppSessionService] = services.sessionService,
		},
	}, {
		Children = React.createElement(React.Fragment, nil, props.children),
	})
end

return React.memo(SduiInExperienceHost)