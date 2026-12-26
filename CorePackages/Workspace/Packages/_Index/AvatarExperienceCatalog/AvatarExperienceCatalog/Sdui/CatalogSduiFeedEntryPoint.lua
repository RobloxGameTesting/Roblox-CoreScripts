local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local CatalogSduiEntryPoint = require(script.Parent.CatalogSduiEntryPoint)
local getCatalogPageIdentifier = require(script.Parent.Utils.getCatalogPageIdentifier)

local MarketplaceFeedSkeleton = require(AvatarExperienceCatalog.Components.MarketplaceFeedSkeleton.MarketplaceFeedSkeleton)
local CATALOG_RESULTS_HORIZONTAL_MARGIN = require(AvatarExperienceCatalog.Constants).CATALOG_RESULTS_HORIZONTAL_MARGIN

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXMarketplaceLoadingSkeleton = AvatarExperienceFlags.FFlagAXMarketplaceLoadingSkeleton
local FFlagAXSduiFeedPublishesBreakpoint = AvatarExperienceFlags.FFlagAXSduiFeedPublishesBreakpoint
local FFlagAXMarketplaceBreakpointMismatchCounter = AvatarExperienceFlags.FFlagAXMarketplaceBreakpointMismatchCounter
local FFlagAXSduiFeedMaintainScrollOnSeeAll = AvatarExperienceFlags.FFlagAXSduiFeedMaintainScrollOnSeeAll
local FFlagAXScrollTelemetryIntegration2 = require(parent.SharedFlags).FFlagAXScrollTelemetryIntegration2

local function CatalogSduiFeedEntryPoint(props, ref)
	local loadingSlot = if FFlagAXMarketplaceLoadingSkeleton then React.createElement(MarketplaceFeedSkeleton) else nil

	local createElement = React.createElement
	local context = props.context
	local catalogPageIdentifier = getCatalogPageIdentifier(props.context)
	local size = props.Size
	local automaticSize = props.AutomaticSize
	local position = props.Position

	local onScroll = props.onScroll
	local requestImpressionsSignal = props.requestImpressionsSignal

	local breakpointOptions

	if FFlagAXSduiFeedPublishesBreakpoint or FFlagAXMarketplaceBreakpointMismatchCounter then
		breakpointOptions = {
			horizontalInset = if FFlagAXSduiFeedPublishesBreakpoint then CATALOG_RESULTS_HORIZONTAL_MARGIN * 2 else nil,

			publishToStore = if FFlagAXSduiFeedPublishesBreakpoint then true else nil,
			measurementSource = FFlagAXMarketplaceBreakpointMismatchCounter and "SduiFeed" or nil,
		}
	else
		breakpointOptions = nil
	end

	local props2 = {
		context = context,
		identifier = catalogPageIdentifier,
		Size = size,
		AutomaticSize = automaticSize,
		Position = position,
		loadingSlot = loadingSlot,
		onScroll = onScroll,
		requestImpressionsSignal = requestImpressionsSignal,
		breakpointOptions = breakpointOptions,
		scrollPositionRef = if FFlagAXSduiFeedMaintainScrollOnSeeAll then props.scrollPositionRef else nil,
		scrollRestoreRef = if FFlagAXSduiFeedMaintainScrollOnSeeAll then props.scrollRestoreRef else nil,
		scrollPerformanceIntervalName =
			if FFlagAXScrollTelemetryIntegration2 then props.scrollPerformanceIntervalName else nil,

		ref = ref,
	}

	return createElement(CatalogSduiEntryPoint, props2)
end

return React.forwardRef(CatalogSduiFeedEntryPoint)