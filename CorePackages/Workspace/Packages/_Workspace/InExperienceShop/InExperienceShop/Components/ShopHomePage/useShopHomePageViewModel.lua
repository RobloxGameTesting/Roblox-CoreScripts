local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local AppCommonLib = require(parent.AppCommonLib)
local Signal = AppCommonLib.Signal

local CategorySection = require(InExperienceShop.Components.CategorySection)
local FFlagEnableCategoryLoggingInShop = require(InExperienceShop.Flags.FFlagEnableCategoryLoggingInShop)
local FFlagEnableShopRobuxBuyTelemetry = require(InExperienceShop.Flags.FFlagEnableShopRobuxBuyTelemetry)
local Types = require(InExperienceShop.Types)

local ShopHomePageView = require(script.Parent.ShopHomePageView)

local function useShopHomePageViewModel(props)
	local itemsPerRow = props.itemsPerRow
	local signal = React.useMemo(function()
		return Signal.new()
	end, {})

	local onScroll = React.useCallback(function(_)
		if signal then
			signal:fire()
		end
	end, { signal })

	local renderItem = React.useCallback(
		function(p)
			local item = p.item
			return React.createElement(CategorySection, {
				sectionId = item.id,
				categoryType = if FFlagEnableCategoryLoggingInShop or FFlagEnableShopRobuxBuyTelemetry
					then item.categoryType
					else nil,

				stableCategoryId = if FFlagEnableCategoryLoggingInShop then item.stableCategoryId else nil,
				categoryGroup = if FFlagEnableCategoryLoggingInShop then item.categoryGroup else nil,
				categoryName = if FFlagEnableCategoryLoggingInShop then item.name else nil,
				title = item.name,
				items = item.items,
				robuxPackages = item.robuxPackages,
				featuredRobuxPackage = item.featuredRobuxPackage,
				paymentSessionId = item.paymentSessionId,
				bonusJwt = item.bonusJwt,
				itemsPerRow = itemsPerRow,
				onCategoryActivated = props.onCategoryActivated,
				onItemActivated = props.onItemActivated,
				isPageVisible = props.Visible ~= false,
				scrollImpressionsSignal = signal,
				LayoutOrder = p.index,
			})
		end,
		{
			itemsPerRow,
			props.onCategoryActivated,
			props.onItemActivated,
			props.Visible,
			signal,
		}
	)

	local keyExtractor = React.useCallback(function(p)
		return p.id
	end, {})

	return {
		data = props.sections,
		renderItem = renderItem,
		keyExtractor = keyExtractor,
		LayoutOrder = props.LayoutOrder,
		Visible = props.Visible,
		onScroll = onScroll,
	}
end

return useShopHomePageViewModel