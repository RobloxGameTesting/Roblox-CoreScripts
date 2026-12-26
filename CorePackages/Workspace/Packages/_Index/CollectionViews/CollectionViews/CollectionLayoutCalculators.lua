local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent

local Style = require(parent.Style)
local Foundation = require(parent.Foundation)

local Responsive = require(parent.Responsive)
local hasExtraPlatformInset = Responsive.HardwareSafeAreaInsets.hasExtraPlatformInset

local ArgCheck = require(parent.ArgCheck)
local calculateNumColumns = require(CollectionViews.calculateNumColumns)
local CollectionViewTypes = require(CollectionViews.CollectionViewTypes)
local CollectionItemSize = CollectionViewTypes.CollectionItemSize

local defineFastInt = game:DefineFastInt("XSmallCollectionItemMinItemCount", 3)
local defineFastInt2 = game:DefineFastInt("XSmallCollectionItemMaxItemCount", 20)
local defineFastInt3 = game:DefineFastInt("XSmallCollectionItemMinItemWidth", 100)
local defineFastInt4 = game:DefineFastInt("XSmallCollectionItemVerticalGap", 16)
local defineFastInt5 = game:DefineFastInt("XSmallCollectionItemFractionalPercent", 15)

local defineFastInt6 = game:DefineFastInt("SmallCollectionItemMinItemCount", 3)
local defineFastInt7 = game:DefineFastInt("SmallCollectionItemMaxItemCount", 12)
local defineFastInt8 = game:DefineFastInt("SmallCollectionItemMinItemWidth", 150)
local defineFastInt9 = game:DefineFastInt("SmallCollectionItemVerticalGap", 16)
local defineFastInt10 = game:DefineFastInt("SmallCollectionItemFractionalPercent", 15)

local defineFastInt11 = game:DefineFastInt("MediumCollectionItemMinItemCount", 2)
local defineFastInt12 = game:DefineFastInt("MediumCollectionItemMaxItemCount", 6)
local defineFastInt13 = game:DefineFastInt("MediumCollectionItemMinItemWidth", 233)
local defineFastInt14 = game:DefineFastInt("MediumCollectionItemVerticalGap", 16)
local defineFastInt15 = game:DefineFastInt("MediumCollectionItemFractionalPercent", 15)

local defineFastInt16 = game:DefineFastInt("LargeCollectionItemMinItemCount", 1)
local defineFastInt17 = game:DefineFastInt("LargeCollectionItemMaxItemCount", 4)
local defineFastInt18 = game:DefineFastInt("LargeCollectionItemMinItemWidth", 300)
local defineFastInt19 = game:DefineFastInt("LargeCollectionItemVerticalGap", 16)
local defineFastInt20 = game:DefineFastInt("LargeCollectionItemFractionalPercent", 30)

local defineFastInt21 = game:DefineFastInt("XLargeCollectionItemMinItemCount", 1)
local defineFastInt22 = game:DefineFastInt("XLargeCollectionItemMaxItemCount", 1)
local defineFastInt23 = game:DefineFastInt("XLargeCollectionItemMinItemWidth", 300)
local defineFastInt24 = game:DefineFastInt("XLargeCollectionItemVerticalGap", 16)
local defineFastInt25 = game:DefineFastInt("XLargeCollectionItemFractionalPercent", 10)

local v = defineFastInt25 / 100
local v2 = defineFastInt20 / 100
local v3 = defineFastInt15 / 100
local v4 = defineFastInt10 / 100
local v5 = defineFastInt5 / 100

local FFlagLuaAppLayoutParamsInContext = require(parent.SharedFlags).FFlagLuaAppLayoutParamsInContext

local function scaleSizeForPlatform(defineFastInt: number, p) -- 18 equivalent calls inferred from this helper
	return defineFastInt * (if FFlagLuaAppLayoutParamsInContext then p.Config.UI.Scale else p.Stroke.Standard)
end

local function getLegacySideMargin(p: number, props)
	if scaleSizeForPlatform(1024, props) > p then -- inferred equivalent call
		if FFlagLuaAppLayoutParamsInContext then
			return props.Padding.Medium
		end
		return props.Size.Size_300
	elseif scaleSizeForPlatform(1280, props) > p then -- inferred equivalent call
		return scaleSizeForPlatform(18, props) -- inferred equivalent call
	elseif scaleSizeForPlatform(1440, props) > p then -- inferred equivalent call
		if FFlagLuaAppLayoutParamsInContext then
			return props.Margin.Medium
		end
		return props.Size.Size_600
	elseif scaleSizeForPlatform(1920, props) > p then -- inferred equivalent call
		return scaleSizeForPlatform(34, props) -- inferred equivalent call
	elseif scaleSizeForPlatform(2260, props) > p then -- inferred equivalent call
		return scaleSizeForPlatform(38, props) -- inferred equivalent call
	elseif FFlagLuaAppLayoutParamsInContext then
		return props.Margin.Large
	end
	return props.Size.Size_1200
end

local function getLegacyColumnGap(p: number, p2) -- 1 equivalent call inferred from this helper
	if p < 1024 then
		if FFlagLuaAppLayoutParamsInContext then
			return p2.Gap.Medium
		end
		return p2.Size.Size_300
	elseif p < 1280 then
		return 18
	end
	if FFlagLuaAppLayoutParamsInContext then
		return p2.Gap.XXLarge
	end
	return p2.Size.Size_600
end

local function calculateSideMargin(_: number, data, p: number)
	if hasExtraPlatformInset() then
		if FFlagLuaAppLayoutParamsInContext then
			return data.Size.Size_1600
		end
		return data.Size.Size_1600
	end

	return getLegacySideMargin(p, data)
end

local function calculateColumnGap(_: number, p, p2: number)
	return getLegacyColumnGap(p2, p) -- inferred equivalent call
end

local function calculateNumColumnsForCollection(p: number, p2: number, p3: number, p4, p5)
	local scaledSize, v, v6

	if p4 == CollectionItemSize.XLarge then
		scaledSize = scaleSizeForPlatform(defineFastInt23, p5) -- inferred equivalent call
		v = defineFastInt21
		v6 = defineFastInt22
	elseif p4 == CollectionItemSize.Large then
		scaledSize = scaleSizeForPlatform(defineFastInt18, p5) -- inferred equivalent call
		v = defineFastInt16
		v6 = defineFastInt17
	elseif p4 == CollectionItemSize.Medium then
		scaledSize = scaleSizeForPlatform(defineFastInt13, p5) -- inferred equivalent call
		v = defineFastInt11
		v6 = defineFastInt12
	elseif p4 == CollectionItemSize.Small then
		ArgCheck.assert(p4 == CollectionItemSize.Small)
		scaledSize = scaleSizeForPlatform(defineFastInt8, p5) -- inferred equivalent call
		v = defineFastInt6
		v6 = defineFastInt7
	else
		ArgCheck.assert(p4 == CollectionItemSize.XSmall)
		scaledSize = scaleSizeForPlatform(defineFastInt3, p5) -- inferred equivalent call
		v = defineFastInt
		v6 = defineFastInt2
	end
	local difference = p - p2 * 2
	return calculateNumColumns(scaledSize, p3, v, v6, difference)
end

local function calculateVerticalPadding(p, p2)
	if p2 == CollectionItemSize.XLarge then
		return scaleSizeForPlatform(defineFastInt24, p) -- inferred equivalent call
	elseif p2 == CollectionItemSize.Large then
		return scaleSizeForPlatform(defineFastInt19, p) -- inferred equivalent call
	elseif p2 == CollectionItemSize.Medium then
		return scaleSizeForPlatform(defineFastInt14, p) -- inferred equivalent call
	elseif p2 == CollectionItemSize.Small then
		return scaleSizeForPlatform(defineFastInt9, p) -- inferred equivalent call
	end
	return scaleSizeForPlatform(defineFastInt4, p) -- inferred equivalent call
end

local function calculateMaxTilesToShow(p: string): number?
	if p == Responsive.Input.Directional then
		return 20
	end
	return nil
end

local function calculateFractionalItemAmount(p, p2: string)
	if p == CollectionItemSize.XLarge then
		return if p2 == Responsive.Input.Directional then 0 else v
	elseif p == CollectionItemSize.Large then
		return if p2 == Responsive.Input.Directional then 0 else v2
	elseif p == CollectionItemSize.Medium then
		return if p2 == Responsive.Input.Directional then 0 else v3
	elseif p == CollectionItemSize.Small then
		return if p2 == Responsive.Input.Directional then 0 else v4
	end
	return if p2 == Responsive.Input.Directional then 0 else v5
end

local function calculateLoadMoreThreshold(x: number): number
	return math.max(1000, x)
end

return {
	calculateNumColumns = calculateNumColumnsForCollection,
	calculateSideMargin = calculateSideMargin,
	calculateColumnGap = calculateColumnGap,
	calculateVerticalPadding = calculateVerticalPadding,
	calculateFractionalItemAmount = calculateFractionalItemAmount,
	calculateMaxTilesToShow = calculateMaxTilesToShow,
	calculateLoadMoreThreshold = calculateLoadMoreThreshold,
}