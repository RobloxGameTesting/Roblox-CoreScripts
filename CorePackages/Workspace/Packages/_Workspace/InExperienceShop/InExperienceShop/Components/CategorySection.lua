local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local View = Foundation.View
local SectionTitle = require(InExperienceShop.Components.SectionTitle)
local ItemGrid = require(InExperienceShop.Components.ItemGrid)
local ShopItemTile = require(InExperienceShop.Components.ShopItemTile)
local RobuxPackageTileContainer = require(InExperienceShop.Components.RobuxPackageTileContainer)
local ItemRow = require(InExperienceShop.Components.ItemRow)
local Constants = require(InExperienceShop.Constants)
local computeShopRowTileWidths = require(InExperienceShop.Components.computeShopRowTileWidths)
local computeRobuxPackageMediaHeightScale = computeShopRowTileWidths.computeRobuxPackageMediaHeightScale
local FFlagEnableCategoryLoggingInShop = require(InExperienceShop.Flags.FFlagEnableCategoryLoggingInShop)
local Analytics = require(InExperienceShop.Analytics)
local shopPageType = if Analytics then Analytics.Constants.ShopPageType else nil

local ShopPageType = require(InExperienceShop.Analytics.Constants).ShopPageType
local useShopImpressionsDetector = require(InExperienceShop.Hooks.useShopImpressionsDetector)

local Types = require(InExperienceShop.Types)

local function shopItemTileFlexItem(growRatio: number) -- 1 equivalent call inferred from this helper
	return {
		FlexMode = Enum.UIFlexMode.Custom,
		GrowRatio = growRatio,
		ShrinkRatio = 1,
		ItemLineAlignment = Enum.ItemLineAlignment.Stretch,
	}
end

local function explicitWidthFlexItem() -- 1 equivalent call inferred from this helper
	return {
		FlexMode = Enum.UIFlexMode.None,
		GrowRatio = 0,
		ShrinkRatio = 0,
		ItemLineAlignment = Enum.ItemLineAlignment.Stretch,
	}
end

local function resolveTileWidth(props, layoutOrder: number, data) -- 2 equivalent calls inferred from this helper
	if data == nil or data.rowWidth <= 0 then
		return nil
	end

	if data.isFeaturedDoubleWidthRobux(props, layoutOrder) and data.featuredRobuxWidth ~= nil then
		return data.featuredRobuxWidth
	end

	return data.shopWidth
end

local function resolveRobuxMediaHeightScale(data) -- 1 equivalent call inferred from this helper
	if data == nil or data.shopWidth <= 0 then
		return nil
	end

	return computeRobuxPackageMediaHeightScale(data.shopWidth, data.gap)
end

local function tileWrapperProps(xOffset: number?, growRatio: number)
	if xOffset ~= nil and xOffset > 0 then
		return {
			tag = "size-full-0 auto-y",
			Size = UDim2.fromOffset(xOffset, 0),
			flexItem = explicitWidthFlexItem(), -- inferred equivalent call
		}
	end

	return {
		tag = "size-full-0 auto-y",
		Size = UDim2.fromOffset(0, 0),
		flexItem = shopItemTileFlexItem(growRatio), -- inferred equivalent call
	}
end

local function shopItemFromRobuxPackage(robuxPackage) -- 2 equivalent calls inferred from this helper
	return {
		id = robuxPackage.id,
		name = tostring(robuxPackage.robuxAmount),
		thumbnail = robuxPackage.robuxImage,
	}
end

local function getTileLoggingProps(
	gridPositionColumn: number,
	data,
	categoryId: string,
	categoryType: string?,
	stableCategoryId: string?,
	categoryGroup: string?,
	categoryName: string?
) -- 1 equivalent call inferred from this helper
	local gridPositionRow = if data then data.gridPositionRow else nil

	return {
		categoryId = categoryId,
		categoryType = categoryType,
		stableCategoryId = stableCategoryId,
		categoryGroup = categoryGroup,
		categoryName = categoryName,
		gridPositionRow = gridPositionRow,
		gridPositionColumn = gridPositionColumn,
	}
end

local function CategorySection(props)
	local hasRobuxPackages = props.robuxPackages ~= nil and #props.robuxPackages > 0
	local featuredRobuxPackage = props.featuredRobuxPackage
	local flag = featuredRobuxPackage ~= nil

	local onItemActivated = props.onItemActivated

	local isPageVisible = props.isPageVisible ~= false

	local shopImpressionsDetector = useShopImpressionsDetector({
		pageType = if shopPageType then shopPageType.Home else "",
		isPageActive = isPageVisible,
		externalScrollSignal = props.scrollImpressionsSignal,
	})

	local items = React.useMemo(
		function()
			if hasRobuxPackages then
				local robuxPackages = props.robuxPackages

				local halfItemsPerRow = math.floor(props.itemsPerRow / 2)
				local count = math.min(#robuxPackages, Constants.ITEMS_PER_SECTION, halfItemsPerRow)
				local result = table.create(count)
				for i = 1, count do
					result[i] = shopItemFromRobuxPackage(robuxPackages[i]) -- inferred equivalent call
				end
				return result
			end

			if props.featuredRobuxPackage ~= nil then
				local clamped = math.max(props.itemsPerRow - 2, 0)
				local count = math.min(#props.items, Constants.ITEMS_PER_SECTION, clamped)
				local result = table.create(count + 1)
				result[1] = shopItemFromRobuxPackage(props.featuredRobuxPackage) -- inferred equivalent call
				for i = 1, count do
					result[i + 1] = props.items[i]
				end
				return result
			end

			local min = math.min(#props.items, Constants.ITEMS_PER_SECTION, props.itemsPerRow)
			return table.move(props.items, 1, min, 1, {})
		end,
		{
			props.items,
			props.robuxPackages,
			props.featuredRobuxPackage,
			props.itemsPerRow,
			hasRobuxPackages,
			flag,
		}
	)

	local result = React.useMemo(function()
		if hasRobuxPackages then
			local robuxPackagesById = {}
			for _, robuxPackage in props.robuxPackages do
				robuxPackagesById[robuxPackage.id] = robuxPackage
			end
			return robuxPackagesById
		end

		if props.featuredRobuxPackage ~= nil then
			local featuredRobuxPackage = props.featuredRobuxPackage
			return { [featuredRobuxPackage.id] = featuredRobuxPackage }
		end

		return nil
	end, { props.robuxPackages, props.featuredRobuxPackage, hasRobuxPackages })

	local renderTile = React.useCallback(
		function(props2, layoutOrder: number, data)
			local tileLoggingProps = getTileLoggingProps( -- inferred equivalent call
				layoutOrder,
				data,
				props.sectionId,
				if FFlagEnableCategoryLoggingInShop then props.categoryType else nil,
				if FFlagEnableCategoryLoggingInShop then props.stableCategoryId else nil,
				if FFlagEnableCategoryLoggingInShop then props.categoryGroup else nil,
				if FFlagEnableCategoryLoggingInShop then props.categoryName else nil
			)
			local pkg = if result ~= nil then result[props2.id] else nil
			if pkg ~= nil then
				local growRatio = if hasRobuxPackages or flag and layoutOrder == 1 then 2 else 1

				local tileWrapperProps2 = tileWrapperProps(resolveTileWidth(props2, layoutOrder, data), growRatio) -- inferred equivalent call

				return React.createElement(View, {
					tag = tileWrapperProps2.tag,
					Size = tileWrapperProps2.Size,
					flexItem = tileWrapperProps2.flexItem,
					LayoutOrder = layoutOrder,
				}, {
					Tile = React.createElement(RobuxPackageTileContainer, {
						pkg = pkg,
						paymentSessionId = props.paymentSessionId,
						bonusJwt = props.bonusJwt,
						onBonusItemActivated = onItemActivated,
						mediaHeightScale = resolveRobuxMediaHeightScale(data), -- inferred equivalent call
						categoryId = tileLoggingProps.categoryId,
						categoryType = props.categoryType,
						stableCategoryId = tileLoggingProps.stableCategoryId,
						categoryGroup = tileLoggingProps.categoryGroup,
						categoryName = tileLoggingProps.categoryName,
						gridPositionRow = tileLoggingProps.gridPositionRow,
						gridPositionColumn = tileLoggingProps.gridPositionColumn,
						shopPageType = if shopPageType then shopPageType.Home else nil,
					}),
				})
			end

			local tileWrapperProps2 = tileWrapperProps(resolveTileWidth(props2, layoutOrder, data), 1) -- inferred equivalent call

			return React.createElement(View, {
				tag = tileWrapperProps2.tag,
				Size = tileWrapperProps2.Size,
				flexItem = tileWrapperProps2.flexItem,
				LayoutOrder = layoutOrder,
			}, {
				Tile = React.createElement(ShopItemTile, {
					itemId = props2.id,
					itemType = props2.itemType,
					name = props2.name,
					thumbnail = props2.thumbnail,
					price = props2.price,
					userBasePriceInRobux = props2.userBasePriceInRobux,
					universeId = props2.universeId,
					categoryId = tileLoggingProps.categoryId,
					categoryType = tileLoggingProps.categoryType,
					stableCategoryId = tileLoggingProps.stableCategoryId,
					categoryGroup = tileLoggingProps.categoryGroup,
					categoryName = tileLoggingProps.categoryName,
					gridPositionRow = tileLoggingProps.gridPositionRow,
					gridPositionColumn = tileLoggingProps.gridPositionColumn,
					onItemActivated = onItemActivated,
					shopPageType = if ShopPageType then ShopPageType.Home else nil,
				}),
			})
		end,
		{
			result,
			onItemActivated,
			onItemActivated,
			hasRobuxPackages,
			flag,
			props.paymentSessionId,
			props.bonusJwt,
			props.sectionId,
			props.categoryType,
			props.stableCategoryId,
			props.categoryGroup,
			props.categoryName,
		}
	)

	local isFeaturedDoubleWidthRobux = React.useMemo(function()
		if hasRobuxPackages then
			return function(_, _: number): boolean
				return true
			end
		end

		if not flag then
			return nil
		end

		local id = featuredRobuxPackage.id
		return function(p, p2: number): boolean
			return p2 == 1 and p.id == id
		end
	end, { hasRobuxPackages, flag, featuredRobuxPackage })

	local callback = React.useCallback(function()
		if props.onCategoryActivated then
			props.onCategoryActivated(props.sectionId)
		end
	end, { props.sectionId, props.onCategoryActivated })

	return React.createElement(View, {
		tag = "col gap-medium size-full-0 auto-y padding-bottom-xlarge",
		LayoutOrder = props.LayoutOrder,
	}, {
		Title = React.createElement(SectionTitle, {
			title = props.title,
			onActivated = if props.onCategoryActivated then callback else nil,
			LayoutOrder = 1,
		}),
		Grid = React.createElement(ItemGrid, {
			items = items,
			itemsPerRow = props.itemsPerRow,
			sectionId = props.sectionId,
			onItemActivated = onItemActivated,
			renderTile = renderTile,
			isFeaturedDoubleWidthRobux = isFeaturedDoubleWidthRobux,
			gridRef = shopImpressionsDetector.gridRef,
			onGridLayoutChange = shopImpressionsDetector.onLayoutChange,
			LayoutOrder = 2,
		}),
		ImpressionsDetector = shopImpressionsDetector.impressionsDetector,
	})
end

return React.memo(CategorySection)