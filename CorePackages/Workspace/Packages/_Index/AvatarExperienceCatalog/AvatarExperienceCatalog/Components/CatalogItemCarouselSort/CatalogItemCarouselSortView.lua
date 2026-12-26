local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)
local Impressions = require(parent.Impressions)
local useImpressionsTagger = Impressions.useImpressionsTagger
local ScreenSizeImpressionsDetector = Impressions.ScreenSizeImpressionsDetector
local AppCommonLib = require(parent.AppCommonLib)
local AppBlox = require(parent.AppBlox)
local ScrollingAppCarousel = AppBlox.ScrollingAppCarousel

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXCatalogItemInformationPopover = AvatarExperienceFlags.FFlagAXCatalogItemInformationPopover
local FFlagAXCatalogUseFixedWidgetPadding = AvatarExperienceFlags.FFlagAXCatalogUseFixedWidgetPadding
local FFlagAXSduiSeeAllClickLogging = AvatarExperienceFlags.FFlagAXSduiSeeAllClickLogging
local FFlagAXSduiSortLegacyBottomPadding = AvatarExperienceFlags.FFlagAXSduiSortLegacyBottomPadding

local WidgetConstants = require(AvatarExperienceCatalog.WidgetConstants)
local resolveWidgetListItemBottomPaddingPx = require(AvatarExperienceCatalog.Utils.resolveWidgetListItemBottomPaddingPx)

local WidgetHeader = AvatarExperienceUIKit.WidgetComponents.WidgetHeader
local WidgetLayout = AvatarExperienceUIKit.WidgetComponents.WidgetLayout
local WidgetListItem = AvatarExperienceUIKit.WidgetComponents.WidgetListItem

local function CatalogItemCarouselSortView(props, ref)
	useImpressionsTagger(props.containerRef, WidgetConstants.WidgetExposureMetadata.TagName, props.widgetRow)
	local tokens = useTokens()
	local flag = props.headerText ~= nil and props.headerText ~= ""
		or props.headerDescription ~= nil and props.headerDescription ~= ""
		or props.seeAllCallback ~= nil

	local items = {
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, props.itemGap),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
		}),
	}
	for _, visibleItem in props.visibleItems do
		items[`item-{visibleItem.absoluteIndex}`] = props.renderTile({
			id = visibleItem.id,
			type = visibleItem.type,
			gridInformation = visibleItem.gridInformation,
		}, visibleItem.absoluteIndex)
	end

	return React.createElement(WidgetListItem, {
		ref = ref,
		padding = {
			bottom = UDim.new(
				0,
				if FFlagAXSduiSortLegacyBottomPadding then tokens.Size.Size_600 elseif FFlagAXCatalogUseFixedWidgetPadding then tokens.Size.Size_800 else resolveWidgetListItemBottomPaddingPx(tokens)
			),
		},
		horizontalMargin = props.horizontalMargin,
	}, {
		Widget = React.createElement(WidgetLayout, {
			headerSlot = if flag
				then React.createElement(WidgetHeader, {
					titleText = props.headerText,
					descriptionText = props.headerDescription,
					informationPopoverText =
						if FFlagAXCatalogItemInformationPopover then props.informationPopoverText else nil,

					onInformationIconActivated =
						if FFlagAXCatalogItemInformationPopover then props.onInformationIconActivated else nil,

					seeAllCallback = props.seeAllCallback,
					seeAllRef = if FFlagAXSduiSeeAllClickLogging then props.seeAllRef else nil,
					LayoutOrder = 1,
				})
				else nil,

			contentSlot = React.createElement(React.Fragment, nil, {
				["Widget_" .. props.widgetId] = React.createElement(
					"Frame",
					{
						Size = UDim2.new(1, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						BackgroundTransparency = 1,
						ref = props.containerRef,
						[React.Tag] = "data-testid=CatalogItemCarouselSortView",
					},
					React.createElement(ScrollingAppCarousel, {
						items = items,
						index = math.max(1, math.min(props.carouselIndex, math.max(1, props.carouselItemCount))),
						styleProps = props.carouselArrowStyleProps,
						itemCount = props.carouselItemCount,
						itemWidth = math.max(1, props.itemWidth),
						itemPadding = props.itemGap,
						carouselMargin = props.carouselMargin,
						carouselHeight = 0,
						canvasWidth = math.max(1, props.canvasWidth),
						onChangeCanvasPosition = props.onScrollChanged,
						onRefCallback = props.onScrollChanged,
						shouldExpandToFitContentHeight = true,
					})
				),
				ImpressionsDetector = React.createElement(ScreenSizeImpressionsDetector, {
					onRequestImpressionsSignal = props.onItemsUpdatedSignal,
					onImpressionsDetected = props.onImpressionsDetected,
					filterImpressionFunc = props.filterImpressionFunc,
					impressionsTag = props.impressionsKey,
				}),
			}),
		}),
	})
end

return React.forwardRef(CatalogItemCarouselSortView)