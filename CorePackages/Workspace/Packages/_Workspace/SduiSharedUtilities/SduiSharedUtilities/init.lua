local SduiResponseType = require(script.SduiIntegrationTypes).SduiResponseType
local SduiRequestConcurrencyPolicy = require(script.SduiIntegrationTypes).SduiRequestConcurrencyPolicy
local SduiLoadTimer = require(script.SduiLoadTimer)
local SduiSurfaceLoadTimeTracker = require(script.SduiSurfaceLoadTimeTracker)
local SduiIntegrationTypes = require(script.SduiIntegrationTypes)
local SduiPageAnalytics = require(script.SduiPageAnalytics)
local parent = script.Parent
local SduiCoreSystem = require(parent.SduiCoreSystem)

local FFlagHomePageRefetchOnDataHydrationAccountReset = require(parent.SharedFlags).FFlagHomePageRefetchOnDataHydrationAccountReset
local FFlagSduiApiStoreUpdateInputData = require(parent.SharedFlags).FFlagSduiApiStoreUpdateInputData
local FFlagSduiPreloadImageClientHint = require(parent.SharedFlags).FFlagSduiPreloadImageClientHint

return {
	["jest.config"] = script["jest.config"],
	["jest.mockDataModel.config"] = script["jest.mockDataModel.config"],

	SduiFocusTags = require(script.FocusNavigation.SduiFocusTags),
	OnNavigateBackWrapper = require(script.FocusNavigation.NavigateBackBindings).OnNavigateBackWrapper,
	useOnNavigateBack = function(callback, p)
		return require(script.FocusNavigation.NavigateBackBindings).useOnNavigateBack(callback, p)
	end,
	useInitialFocusOnTag = function(p: string, tag)
		require(script.FocusNavigation.useInitialFocusOnTag)(p, tag)
	end,
	useSelectionOrderTracking = function(p)
		require(script.FocusNavigation.useSelectionOrderTracking)(p)
	end,
	usePageButtonBindings = function(p, p2, p3)
		return require(script.FocusNavigation.usePageButtonBindings)(p, p2, p3)
	end,
	useBackButtonBinding = function(callback)
		return require(script.FocusNavigation.useBackButtonBinding)(callback)
	end,
	createSduiFocusActivationStore = function()
		return require(script.FocusNavigation.createSduiFocusActivationStore)()
	end,
	getSduiFocusActivationStore = function()
		return require(script.FocusNavigation.getSduiFocusActivationStore)()
	end,
	useSduiFocusActivation = function(p: string?, callback)
		require(script.FocusNavigation.useSduiFocusActivation)(p, callback)
	end,
	createSduiApiStore = require(script.createSduiApiStore),
	getSduiApiStore = require(script.getSduiApiStore),
	SduiInputDataUpdates = if FFlagSduiApiStoreUpdateInputData then require(script.SduiInputDataUpdates) else nil,

	useDataHydrationAccountGeneration = if FFlagHomePageRefetchOnDataHydrationAccountReset
		then require(script.hooks.useDataHydrationAccountGeneration)
		else nil,

	fetchSduiTemplates = function(p, flag: boolean?)
		return require(script.fetchSduiTemplates)(p, flag)
	end,
	createTemplateApiRequestConfig = function(p)
		return require(script.createTemplateApiRequestConfig)(p)
	end,
	handleSduiApiResponse = require(script.handleSduiApiResponse),
	prewarmAppTemplatesOnLaunch = function()
		return require(script.prewarmAppTemplatesOnLaunch)()
	end,
	SduiLoadTimer = SduiLoadTimer,
	SduiSurfaceLoadTimeTracker = SduiSurfaceLoadTimeTracker,
	SduiPageEntryPoint = require(script.SduiPageEntryPoint),
	SduiPageWrapperEntryPoint = require(script.SduiPageWrapperEntryPoint),
	SduiFeedItem = require(script.SduiFeedItem),

	SduiFeedContext = require(script.SduiFeedContext),
	SduiFeedImpressionsDetector = require(script.SduiFeedImpressionsDetector),
	getSpacingAfterFeedItem = require(script.getSpacingAfterFeedItem),
	SduiVerticalFeedRules = require(script.SduiVerticalFeedRules),
	SduiPoolLayoutStoreWiring = require(script.SduiPoolLayoutStoreWiring),
	useFeedVideoScrollCallbacks = require(script.hooks.useFeedVideoScrollCallbacks),
	SduiPageNavigationHeader = require(script.SduiPageNavigationHeader),
	useScrollAwayHeaderPosition = require(script.useScrollAwayHeaderPosition),
	SduiFeatureEntryPoint = require(script.SduiFeatureEntryPoint),
	getSduiTemplateStore = require(script.getSduiTemplateStore),
	getSduiPageEntrySnackbarStore = require(script.getSduiPageEntrySnackbarStore),

	requestTemplateImage = require(script.ImageShare.imageShareHosts).requestTemplateImage,

	ImageShareError = require(script.ImageShare.ImageShareError),

	isImageShareInProgress = require(script.ImageShare.imageShareHosts).isImageShareInProgress,
	PageEntryImageShare = require(script.ImageShare.PageEntryImageShare),
	usePageEntrySnackbar = require(script.usePageEntrySnackbar),
	useComponentConfig = require(script.hooks.useComponentConfig),
	usePreferredTextSizeLineBudget = require(script.hooks.usePreferredTextSizeLineBudget),
	usePublishContainerWidth = require(script.hooks.usePublishContainerWidth),
	useEntrySurfacing = require(script.hooks.useEntrySurfacing),
	useInputData = require(script.hooks.useInputData),
	useSduiPageScopeField = require(script.hooks.useSduiPageScopeField),
	useUiStatus = require(script.hooks.useUiStatus),
	UiStatus = require(script.SduiIntegrationTypes).UiStatus,
	SduiProtobufResponseHelpers = require(script.SduiProtobufResponseHelpers),
	SduiPageAnalytics = SduiPageAnalytics,
	SduiRequestConcurrencyPolicy = SduiRequestConcurrencyPolicy,
	SduiRetryPolicy = require(script.SduiRetryPolicy),
	SduiResponseType = SduiResponseType,
	SduiApiStorePostConfigContentType = require(script.SduiApiStorePostConfig).SduiApiStorePostConfigContentType,
	SduiOverlayEntryPoint = require(script.SduiOverlayEntryPoint),
	getSduiClientPageScope = require(parent.SduiCoreSystem).getSduiClientPageScope,
	usePageScopeRef = require(parent.SduiCoreSystem).usePageScopeRef,
	SduiCapabilities = require(parent.SduiCoreSystem).SduiCapabilities,
	getSduiDataBinder = require(parent.SduiCoreSystem).getSduiDataBinder,
	streamingFeedMergeStrategy = require(script.streamingFeedMergeStrategy),
	buildSduiCollectionInfo = require(script.buildSduiCollectionInfo),
	getPreferredTextSizeLineBudget = require(script.getPreferredTextSizeLineBudget),
	isRobloxContentUrl = if FFlagSduiPreloadImageClientHint then require(script.isRobloxContentUrl) else nil,
}