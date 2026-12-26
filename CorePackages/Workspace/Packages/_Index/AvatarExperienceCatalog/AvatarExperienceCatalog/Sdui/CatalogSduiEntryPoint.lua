local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local AvatarScreen = AvatarExperienceNavigation.Enums.AvatarScreen
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiFeatureEntryPoint = SduiSharedUtilities.SduiFeatureEntryPoint
local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer
local Foundation = require(parent.Foundation)
local fetchCatalogPage = require(script.Parent.fetchCatalogPage)
local useComponentBreakpointSize = require(script.Parent.Hooks.useComponentBreakpointSize)
local getCatalogConfigKey = require(script.Parent.Utils.getCatalogConfigKey)
local CatalogSduiPageContext = require(script.Parent.CatalogSduiPageContext)
local GetCatalogPageRequestIdStore = require(AvatarExperienceCatalog.Stores.GetCatalogPageRequestIdStore)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXSduiFeedPublishesBreakpoint = AvatarExperienceFlags.FFlagAXSduiFeedPublishesBreakpoint
local FFlagAXMarketplaceBreakpointMismatchCounter = AvatarExperienceFlags.FFlagAXMarketplaceBreakpointMismatchCounter
local FFlagAXSduiFeedMaintainScrollOnSeeAll = AvatarExperienceFlags.FFlagAXSduiFeedMaintainScrollOnSeeAll
local FFlagAXSduiPageVariantRequestId = AvatarExperienceFlags.FFlagAXSduiPageVariantRequestId
local FFlagAXSduiPublishRequestIdWithResponse = AvatarExperienceFlags.FFlagAXSduiPublishRequestIdWithResponse
local FFlagAXScrollTelemetryIntegration2 = require(parent.SharedFlags).FFlagAXScrollTelemetryIntegration2

local function CatalogSduiEntryPoint(props, ref)
	local screenSize, onAbsoluteSizeChange = useComponentBreakpointSize(
		nil,
		if FFlagAXSduiFeedPublishesBreakpoint or FFlagAXMarketplaceBreakpointMismatchCounter then props.breakpointOptions else nil
	)

	local loadTimer = React.useMemo(function()
		return SduiLoadTimer.createLoadTimer(AvatarScreen.Catalog)
	end, {})

	local loadTimer2 = if props.loadTimer then props.loadTimer else loadTimer
	local appPage = if props.appPage then props.appPage else AvatarScreen.Catalog

	local catalogPageRequestIdStore = GetCatalogPageRequestIdStore(false)
	local entry = useSignalState(catalogPageRequestIdStore.getPageRequestIdMap)[props.identifier]

	local value = React.useMemo(
		function()
			return {
				identifier = props.identifier,
				scrollPerformanceIntervalName =
					if FFlagAXScrollTelemetryIntegration2 then props.scrollPerformanceIntervalName else nil,

				onScroll = props.onScroll,
				requestImpressionsSignal = props.requestImpressionsSignal,
				scrollPositionRef = if FFlagAXSduiFeedMaintainScrollOnSeeAll then props.scrollPositionRef else nil,
				scrollRestoreRef = if FFlagAXSduiFeedMaintainScrollOnSeeAll then props.scrollRestoreRef else nil,
			}
		end,
		{
			props.identifier,
			if FFlagAXScrollTelemetryIntegration2 then props.scrollPerformanceIntervalName else nil,
			props.onScroll,
			props.requestImpressionsSignal,
			if FFlagAXSduiFeedMaintainScrollOnSeeAll then props.scrollPositionRef else nil,
			if FFlagAXSduiFeedMaintainScrollOnSeeAll then props.scrollRestoreRef else nil,
		}
	)

	React.useEffect(function()
		if FFlagAXSduiPublishRequestIdWithResponse then
			catalogPageRequestIdStore.activatePageVariant(props.identifier, screenSize)
		end

		local requestId
		if FFlagAXSduiPublishRequestIdWithResponse then
			requestId = catalogPageRequestIdStore.getPageVariantRequestIdToSend(props.identifier, screenSize)
		elseif FFlagAXSduiPageVariantRequestId then
			requestId = catalogPageRequestIdStore.activatePageVariant(
				props.identifier,
				screenSize
			)
		else
			requestId = catalogPageRequestIdStore.getOrCreatePageRequestId(props.identifier)
		end
		fetchCatalogPage({
			requestId = requestId,
			context = props.context,
			screenSize = screenSize,
		}, loadTimer2)
	end, { loadTimer2, screenSize, props.context, props.identifier, entry, catalogPageRequestIdStore })

	local onRetry = React.useCallback(function()
		if FFlagAXSduiPageVariantRequestId then
			catalogPageRequestIdStore.resetPageVariantRequestId(props.identifier, screenSize)
		else
			catalogPageRequestIdStore.resetPageRequestId(props.identifier)
		end

		local requestId
		if FFlagAXSduiPageVariantRequestId then
			requestId = catalogPageRequestIdStore.activatePageVariant(props.identifier, screenSize)
		else
			requestId = catalogPageRequestIdStore.getOrCreatePageRequestId(props.identifier)
		end
		fetchCatalogPage({
			requestId = requestId,
			context = props.context,
			screenSize = screenSize,
		}, loadTimer2, { forceRefresh = true })
	end, { loadTimer2, screenSize, props.context, props.identifier, catalogPageRequestIdStore })

	return React.createElement(
		CatalogSduiPageContext.Provider,
		{ value = value },
		React.createElement(SduiFeatureEntryPoint, {
			configKey = getCatalogConfigKey(props.context, screenSize),
			identifier = props.identifier,
			appPage = appPage,
			loadTimer = loadTimer2,
			Size = props.Size,
			AutomaticSize = props.AutomaticSize,
			Position = props.Position,
			onAbsoluteSizeChange = onAbsoluteSizeChange,
			onRetry = onRetry,
			shouldDisplayLoading = props.shouldDisplayLoading,
			shouldDisplayError = props.shouldDisplayError,
			loadingSlot = props.loadingSlot,
			errorSlot = props.errorSlot,
			ref = ref,
		})
	)
end
return React.forwardRef(CatalogSduiEntryPoint)