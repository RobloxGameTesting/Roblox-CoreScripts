local AppComposition = script:FindFirstAncestor("AppComposition")
local parent = AppComposition.Parent

local Foundation = require(parent.Foundation)
local Breakpoint = Foundation.Enums.Breakpoint

local AppCompositionTypes = require(AppComposition.AppCompositionTypes)
local AppCompositionEnums = require(AppComposition.AppCompositionEnums)

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableSplitPane = SharedFlags.FFlagEnableSplitPane

local RegionName = AppCompositionEnums.RegionName

local function getRegionOverrides(p) -- 1 equivalent call inferred from this helper
	if p == RegionName.SupportRegion then
		return {
			widthScale = 0.33,
			minWidth = 355,
		}
	end
	return nil
end

local function getBaseConfig(p, data)
	local baseConfig

	if p == Breakpoint.XSmall then
		local size_300 = data.Size.Size_300
		local small = data.Gutter.Small
		baseConfig = {
			margin = size_300,
			gutter = small,
			columns = 3,
			carouselPeek = 2 * size_300,
		}
	elseif p == Breakpoint.Small then
		local small = data.Margin.Small
		local medium = data.Gutter.Medium
		baseConfig = {
			margin = small,
			gutter = medium,
			columns = 6,
			carouselPeek = 2 * small,
		}
	elseif p == Breakpoint.Medium or p == Breakpoint.Large then
		baseConfig = {
			margin = data.Size.Size_800,
			gutter = data.Gutter.Large,
			columns = 12,
			carouselPeek = 0,
		}
	elseif p == Breakpoint.XLarge then
		baseConfig = {
			margin = data.Size.Size_1600,
			gutter = data.Gutter.XLarge,
			columns = 12,
			carouselPeek = 0,
		}
	else
		baseConfig = {
			margin = data.Size.Size_1600,
			gutter = data.Gutter.XLarge,
			columns = 12,
			carouselPeek = 0,
		}
	end

	return baseConfig
end

local function resolveLayout(p, data) -- 1 equivalent call inferred from this helper
	return getBaseConfig(p, data)
end

local function getRegionLayout(p, p2, data)
	local layout = resolveLayout(p2, data) -- inferred equivalent call
	local regionOverrides = getRegionOverrides(p) -- inferred equivalent call
	if regionOverrides then
		layout.width = regionOverrides.width
		layout.widthScale = regionOverrides.widthScale
		layout.minWidth = regionOverrides.minWidth
		layout.maxWidth = regionOverrides.maxWidth
	end
	return layout
end

return {
	getBaseConfig = getBaseConfig,
	resolveLayout = if FFlagEnableSplitPane then resolveLayout else nil,
	getRegionOverrides = if FFlagEnableSplitPane then getRegionOverrides else nil,
	getRegionLayout = if FFlagEnableSplitPane then getRegionLayout else nil,
}