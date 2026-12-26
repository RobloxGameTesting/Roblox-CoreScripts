local AppComposition = script:FindFirstAncestor("AppComposition")
local parent = AppComposition.Parent

local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)

local CompositionConfig = require(AppComposition.CompositionConfig)
local AppCompositionEnums = require(AppComposition.AppCompositionEnums)
local CompositionTags = require(AppComposition.CompositionTags)
local getGlobalViewportBreakpoint = require(AppComposition.getGlobalViewportBreakpoint)
local FFlagEnableSplitPane = require(parent.SharedFlags).FFlagEnableSplitPane
local Display = require(parent.Display)

local defineFastFlag = game:DefineFastFlag("LuaAppScaleDetailWidth", false)

local defineFastFlag2 = game:DefineFastFlag("LuaAppScaleDiscoveryWidth", false)

local Header = CompositionTags.ContentRegion.Header
local Body = CompositionTags.ContentRegion.Body
local Detail = CompositionTags.Layout.Detail
local ClipAtMaxWidth = CompositionTags.Utility.ClipAtMaxWidth
local root = if FFlagEnableSplitPane then CompositionTags.SupportRegion.Root else nil
local collapsed = if FFlagEnableSplitPane then CompositionTags.SupportRegion.Collapsed else nil
local attributeName = FFlagEnableSplitPane and "CompositionSupportMinSize" or nil
local attributeName2 = FFlagEnableSplitPane and "CompositionSupportMaxSize" or nil

local regionOverrides
if FFlagEnableSplitPane then
	regionOverrides = CompositionConfig.getRegionOverrides(AppCompositionEnums.RegionName.SupportRegion)
end

local properties = {
	[`.{Header}`] = {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
	},

	[`.{Header}::UIPadding`] = {
		PaddingLeft = "$CompositionMargin",
		PaddingRight = "$CompositionMargin",
	},

	[`.{Header}::UISizeConstraint`] = { MaxSize = "$CompositionMaxWidthDiscovery" },

	[`.{Body}`] = {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
	},

	[`.{Body}::UIPadding`] = {
		PaddingLeft = "$CompositionMargin",
		PaddingRight = "$CompositionMargin",
	},

	[`.{Body}::UISizeConstraint`] = { MaxSize = "$CompositionMaxWidthDiscovery" },

	[`.{Detail} >> .{Header}::UISizeConstraint`] = { MaxSize = "$CompositionMaxWidthDetail" },
	[`.{Detail} >> .{Body}::UISizeConstraint`] = { MaxSize = "$CompositionMaxWidthDetail" },

	[`.{Body}::StyleQuery #CompositionAtMaxWidthDiscovery`] = { MinSize = "$CompositionClipThresholdDiscovery" },
	[`.{Body}::StyleQuery #CompositionNotAtMaxWidthDiscovery`] = { MaxSize = "$CompositionMaxWidthDiscovery" },
	[`@CompositionAtMaxWidthDiscovery >> .{ClipAtMaxWidth}`] = { ClipsDescendants = true },

	[`.{Detail} >> .{Body}::StyleQuery #CompositionAtMaxWidthDetail`] = { MinSize = "$CompositionClipThresholdDetail" },
	[`.{Detail} >> .{Body}::StyleQuery #CompositionNotAtMaxWidthDetail`] = { MaxSize = "$CompositionMaxWidthDetail" },
	[`@CompositionAtMaxWidthDetail >> .{ClipAtMaxWidth}`] = { ClipsDescendants = true },

	[`.{root}`] = if FFlagEnableSplitPane and regionOverrides and regionOverrides.widthScale
		then {
			Size = UDim2.new(regionOverrides.widthScale, 0, 1, 0),
		}
		else nil,

	[`.{root}::UISizeConstraint`] = if FFlagEnableSplitPane
		then {
			MinSize = "$" .. attributeName,
			MaxSize = "$" .. attributeName2,
		}
		else nil,

	[`.{collapsed}`] = if FFlagEnableSplitPane then { Size = UDim2.new(0, 0, 1, 0) } else nil,
}

local function applyRules(parent, list)
	for k, properties2 in properties do
		local styleRule = Instance.new("StyleRule")
		styleRule.Selector = k
		styleRule.Name = k
		styleRule:SetProperties(properties2)
		styleRule.Parent = parent
		table.insert(list, styleRule)
	end
end

local function setupReactiveAttributes(instance, p)
	local computed = Signals.createComputed(function(p2)
		local globalViewportBreakpoint = getGlobalViewportBreakpoint(p2)
		return CompositionConfig.getBaseConfig(globalViewportBreakpoint, p).margin
	end)

	local computed2 = if FFlagEnableSplitPane
		then Signals.createComputed(function(p2)
			local globalViewportBreakpoint = getGlobalViewportBreakpoint(p2)
			return CompositionConfig.getRegionLayout(
				AppCompositionEnums.RegionName.SupportRegion,
				globalViewportBreakpoint,
				p
			)
		end)
		else nil

	return Signals.createEffect(function(p)
		local offset = computed(p)
		local scaledOffset = offset * 2

		instance:SetAttribute("CompositionMargin", UDim.new(0, offset))

		local platformScale
		if defineFastFlag2 or defineFastFlag then
			local displayStore = Display.GetDisplayStore(p)
			local platformScale2 = if displayStore.getPlatformScale then displayStore.getPlatformScale(p) else 1
			platformScale = if platformScale2 and platformScale2 > 0 then platformScale2 else 1
		end

		instance:SetAttribute(
			"CompositionMaxWidthDiscovery",
			Vector2.new(
				(if defineFastFlag2 then platformScale * 1920 else 1920) + scaledOffset,
				math.huge
			)
		)
		instance:SetAttribute(
			"CompositionClipThresholdDiscovery",
			Vector2.new(
				(if defineFastFlag2 then platformScale * 1920 else 1920) + scaledOffset,
				0
			)
		)

		instance:SetAttribute(
			"CompositionMaxWidthDetail",
			Vector2.new(
				(if defineFastFlag then platformScale * 848 else 848) + scaledOffset,
				math.huge
			)
		)
		instance:SetAttribute(
			"CompositionClipThresholdDetail",
			Vector2.new(
				(if defineFastFlag then platformScale * 848 else 848) + scaledOffset,
				0
			)
		)

		if FFlagEnableSplitPane then
			local result = computed2(p)
			local displayStore = Display.GetDisplayStore(p)
			local platformScale2 = if displayStore.getPlatformScale then displayStore.getPlatformScale(p) else 1
			if not platformScale2 or platformScale2 == 0 then
				platformScale2 = 1
			end
			instance:SetAttribute(attributeName, Vector2.new((result.minWidth or 0) * platformScale2, 0))
			instance:SetAttribute(
				attributeName2,
				Vector2.new((result.maxWidth or math.huge) * platformScale2, math.huge)
			)
		end
	end)
end

local function setupCompositionStyleRules(p, p2)
	local instances = {}

	applyRules(p, instances)

	local fn = setupReactiveAttributes(p, p2)

	return function()
		fn()
		for _, instance in instances do
			instance:Destroy()
		end
	end
end

return setupCompositionStyleRules