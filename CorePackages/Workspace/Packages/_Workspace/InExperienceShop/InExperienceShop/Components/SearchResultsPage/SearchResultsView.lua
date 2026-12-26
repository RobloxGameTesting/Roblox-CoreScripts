local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local View = Foundation.View
local Text = Foundation.Text
local ScrollView = Foundation.ScrollView

local ItemRow = require(InExperienceShop.Components.ItemRow)
local Analytics = require(InExperienceShop.Analytics)
local shopPageType = if Analytics then Analytics.Constants.ShopPageType else nil

local ShopPageType = require(InExperienceShop.Analytics.Constants).ShopPageType
local useShopImpressionsDetector = require(InExperienceShop.Hooks.useShopImpressionsDetector)

local Constants = require(InExperienceShop.Constants)
local Types = require(InExperienceShop.Types)

local text = string.format("Type at least %d characters to search", Constants.SEARCH_MIN_LENGTH)

local v = { emptyText = "CommonUI.Messages.Response.NoResults" }

local function SearchResultsView(props)
	local localization = useLocalization(v)

	local shopImpressionsDetector = useShopImpressionsDetector({
		pageType = if shopPageType then shopPageType.Search else "",
		isPageActive = true,
		externalScrollSignal = nil,
	})

	local onCanvasPositionChanged = React.useCallback(function(_)
		shopImpressionsDetector.onLayoutChange()
	end, { shopImpressionsDetector.onLayoutChange })

	local children = React.useMemo(function()
		if props.state ~= "results" then
			return {}
		end
		local children = {}
		for k, items in props.rows do
			children["Row" .. k] = React.createElement(ItemRow, {
				items = items,
				columnCount = props.columnCount,
				rowIndex = k,
				onItemActivated = props.onItemActivated,
				shopPageType = if ShopPageType then ShopPageType.Search else nil,
				LayoutOrder = k,
			})
		end
		return children
	end, { props.rows, props.columnCount, props.onItemActivated, props.state })

	local text2
	if props.state == "hint" then
		text2 = text
	elseif props.state == "empty" then
		text2 = localization.emptyText
	end

	return React.createElement(View, {
		tag = "fill size-full-0",
		testId = "SearchResultsView",
		LayoutOrder = props.LayoutOrder,
	}, {
		Scroll = if text2 == nil
			then React.createElement(ScrollView, {
				Size = UDim2.fromScale(1, 1),
				onCanvasPositionChanged = onCanvasPositionChanged,
				scroll = {
					AutomaticCanvasSize = Enum.AutomaticSize.Y,

					CanvasSize = UDim2.fromScale(1, 0),
					ScrollingDirection = Enum.ScrollingDirection.Y,

					scrollBarVisibility = Foundation.Enums.Visibility.None,
				},
			}, {
				Content = React.createElement(View, {
					tag = "col gap-medium size-full-0 auto-y padding-x-xlarge padding-bottom-xlarge padding-top-medium",
					ref = shopImpressionsDetector.gridRef,
					onAbsoluteSizeChanged = function(_)
						shopImpressionsDetector.onLayoutChange()
					end,
				}, children),
			})
			else nil,

		ImpressionsDetector = shopImpressionsDetector.impressionsDetector,
		Message = if text2 ~= nil
			then React.createElement(
				View,
				{
					tag = "col align-x-center align-y-center size-full padding-x-xlarge padding-y-xlarge",
					testId = "SearchResultsMessage",
				},
				{
					Label = React.createElement(Text, {
						tag = "auto-xy text-body-medium text-align-x-center content-default",
						Text = text2,
					}),
				}
			)
			else nil,
	})
end

return SearchResultsView