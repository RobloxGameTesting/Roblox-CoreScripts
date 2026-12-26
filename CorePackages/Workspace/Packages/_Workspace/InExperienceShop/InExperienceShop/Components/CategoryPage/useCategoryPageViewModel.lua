local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local View = Foundation.View
local ShopItemTile = require(InExperienceShop.Components.ShopItemTile)
local RobuxPackageTileContainer = require(InExperienceShop.Components.RobuxPackageTileContainer)
local ItemRow = require(InExperienceShop.Components.ItemRow)
local computeShopRowTileWidths = require(InExperienceShop.Components.computeShopRowTileWidths)
local computeRobuxPackageMediaHeightScale = computeShopRowTileWidths.computeRobuxPackageMediaHeightScale
local FFlagEnableCategoryLoggingInShop = require(InExperienceShop.Flags.FFlagEnableCategoryLoggingInShop)
local FFlagEnableShopRobuxBuyTelemetry = require(InExperienceShop.Flags.FFlagEnableShopRobuxBuyTelemetry)
local FFlagShopRobuxTermsDisclosure = require(InExperienceShop.Flags.FFlagShopRobuxTermsDisclosure)
local Constants = require(InExperienceShop.Analytics.Constants)

local Types = require(InExperienceShop.Types)
local findSection = require(InExperienceShop.Utils.findSection)
local ShopPageType = Constants.ShopPageType
local shopPageType = Constants.ShopPageType
local CategoryPageView = require(script.Parent.CategoryPageView)

local v = {}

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

local function useCategoryPageViewModel(props)
	local section = React.useMemo(function()
		return findSection(props.sections, props.sectionId)
	end, { props.sections, props.sectionId })

	local v2 = if section ~= nil then section.items else v
	local categoryType = if FFlagEnableCategoryLoggingInShop and section ~= nil then section.categoryType else nil

	local stableCategoryId =
		if FFlagEnableCategoryLoggingInShop and section ~= nil then section.stableCategoryId else nil

	local categoryGroup = if FFlagEnableCategoryLoggingInShop and section ~= nil then section.categoryGroup else nil

	local name = if FFlagEnableCategoryLoggingInShop and section ~= nil then section.name else nil
	local robuxPackages = if section ~= nil then section.robuxPackages else nil
	local featuredRobuxPackage = if section ~= nil then section.featuredRobuxPackage else nil
	local paymentSessionId = if section ~= nil then section.paymentSessionId else nil
	local bonusJwt = if section ~= nil then section.bonusJwt else nil
	local categoryType2 = if FFlagEnableShopRobuxBuyTelemetry and section ~= nil then section.categoryType else nil

	local flag = robuxPackages ~= nil and #robuxPackages > 0
	local flag2 = featuredRobuxPackage ~= nil

	local onItemActivated = props.onItemActivated

	local items = React.useMemo(function()
		if flag then
			local result = table.create(#robuxPackages)
			for i = 1, #robuxPackages do
				result[i] = shopItemFromRobuxPackage(robuxPackages[i]) -- inferred equivalent call
			end
			return result
		end

		if featuredRobuxPackage ~= nil then
			local result = table.create(#v2 + 1)
			result[1] = shopItemFromRobuxPackage(featuredRobuxPackage) -- inferred equivalent call
			for i = 1, #v2 do
				result[i + 1] = v2[i]
			end
			return result
		end

		return v2
	end, { v2, robuxPackages, featuredRobuxPackage, flag })

	local result = React.useMemo(function()
		if flag then
			local robuxPackagesById = {}
			for _, robuxPackage in robuxPackages do
				robuxPackagesById[robuxPackage.id] = robuxPackage
			end
			return robuxPackagesById
		end

		if featuredRobuxPackage ~= nil then
			return { [featuredRobuxPackage.id] = featuredRobuxPackage }
		end

		return nil
	end, { robuxPackages, featuredRobuxPackage, flag })

	local renderTile = React.useCallback(
		function(props2, layoutOrder: number, data)
			local tileLoggingProps = getTileLoggingProps( -- inferred equivalent call
				layoutOrder, data, props.sectionId, categoryType, stableCategoryId, categoryGroup, name
			)

			local pkg = if result ~= nil then result[props2.id] else nil
			if pkg ~= nil then
				local growRatio = if flag or flag2 and layoutOrder == 1 then 2 else 1

				local tileWrapperProps2 = tileWrapperProps(resolveTileWidth(props2, layoutOrder, data), growRatio) -- inferred equivalent call

				return React.createElement(View, {
					tag = tileWrapperProps2.tag,
					Size = tileWrapperProps2.Size,
					flexItem = tileWrapperProps2.flexItem,
					LayoutOrder = layoutOrder,
				}, {
					Tile = React.createElement(RobuxPackageTileContainer, {
						pkg = pkg,
						paymentSessionId = paymentSessionId,
						bonusJwt = bonusJwt,
						onBonusItemActivated = onItemActivated,
						mediaHeightScale = resolveRobuxMediaHeightScale(data), -- inferred equivalent call
						categoryId = tileLoggingProps.categoryId,
						categoryType = if categoryType2 ~= nil then categoryType2 else tileLoggingProps.categoryType,
						stableCategoryId = tileLoggingProps.stableCategoryId,
						categoryGroup = tileLoggingProps.categoryGroup,
						categoryName = tileLoggingProps.categoryName,
						gridPositionRow = tileLoggingProps.gridPositionRow,
						gridPositionColumn = tileLoggingProps.gridPositionColumn,
						shopPageType = if shopPageType then shopPageType.Category else nil,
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
					shopPageType = if ShopPageType then ShopPageType.Category else nil,
				}),
			})
		end,
		{
			result,
			onItemActivated,
			onItemActivated,
			flag,
			flag2,
			paymentSessionId,
			bonusJwt,
			categoryType2,
			props.sectionId,
			categoryType,
			stableCategoryId,
			categoryGroup,
			name,
		}
	)

	local isFeaturedDoubleWidthRobux = React.useMemo(function()
		if flag then
			return function(_, _: number): boolean
				return true
			end
		end

		if not flag2 then
			return nil
		end

		local id = featuredRobuxPackage.id
		return function(p, p2: number): boolean
			return p2 == 1 and p.id == id
		end
	end, { flag, flag2, featuredRobuxPackage })

	return {
		items = items,
		itemsPerRow = props.itemsPerRow,
		sectionId = props.sectionId,
		onItemActivated = onItemActivated,
		renderTile = renderTile,
		isFeaturedDoubleWidthRobux = isFeaturedDoubleWidthRobux,
		showRobuxTermsDisclosure = FFlagShopRobuxTermsDisclosure and flag,
		LayoutOrder = props.LayoutOrder,
	}
end

return useCategoryPageViewModel