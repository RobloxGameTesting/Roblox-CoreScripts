local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local AppPageShell = require(parent.AppPageShell)
local Signals = require(parent.Signals)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiVerticalFeedRules = require(SduiSharedUtilities.SduiVerticalFeedRules)
local SduiIntegrationTypes = require(SduiSharedUtilities.SduiIntegrationTypes)
local getComponentConfigProp = SduiCoreSystem.getComponentConfigProp

local v = {}

local function isSet(prop): boolean -- 1 equivalent call inferred from this helper
	return prop ~= nil and prop ~= false and prop ~= 0 and prop ~= ""
end

local list = { "enableBackToTop", "feedTopMargin", "contentTag", "onScrollToEnd" }

local function readProp(p, p2, p3: string?) -- 8 equivalent calls inferred from this helper
	return if p3 ~= nil then getComponentConfigProp(p2, p3, p) else nil
end

local function readRootProps(p, p2, data)
	local data2 = p2.isComponentFilteredSignal ~= nil and p2.isComponentFilteredSignal(p).data == true
	local componentConfigProp, v2 = getComponentConfigProp(p2, data.itemsProp, p)
	local scrollOnlyProp
	for _, item in list do
		if isSet(readProp(p, p2, item)) then -- inferred equivalent call
			scrollOnlyProp = item
			break
		end
	end
	return {
		configs = if data2 then v else componentConfigProp or v,

		lacksItemsProp = not data2 and v2 == nil,
		gapBetween = readProp(p, p2, data.itemGapProp), -- inferred equivalent call
		gapAfterFirst = readProp(p, p2, data.gapAfterFirstItemProp), -- inferred equivalent call
		samePoolGap = readProp(p, p2, data.samePoolItemGapProp), -- inferred equivalent call
		pageBottomPadding = readProp(p, p2, "pageBottomPadding"), -- inferred equivalent call
		impressionsTag = readProp(p, p2, "impressionsTag"), -- inferred equivalent call
		selectionBehaviorLeft = readProp(p, p2, "selectionBehaviorLeft"), -- inferred equivalent call
		selectionBehaviorRight = readProp(p, p2, "selectionBehaviorRight"), -- inferred equivalent call
		scrollOnlyProp = scrollOnlyProp,
	}
end

local function getEntryOrder(data)
	local keys = {}
	local childComponentTypes = {}
	for key, config in data.configs do
		local childComponentType = SduiVerticalFeedRules.getChildComponentType(config, data.sduiContext)
		if childComponentType ~= nil then
			table.insert(keys, key)
			childComponentTypes[key] = childComponentType
		elseif data.onEntryWithoutComponentType then
			data.onEntryWithoutComponentType(key)
		end
	end
	local function layoutOrderOf(key: number) -- 2 equivalent calls inferred from this helper
		return SduiVerticalFeedRules.getChildLayoutOrder(data.configs[key], key)
	end
	table.sort(keys, function(a: number, b: number): boolean
		local layoutOrder = layoutOrderOf(a) -- inferred equivalent call
		local layoutOrder2 = layoutOrderOf(b) -- inferred equivalent call
		return if layoutOrder ~= layoutOrder2 then layoutOrder < layoutOrder2 else a < b
	end)
	return keys, childComponentTypes
end

local function buildListContent(data)
	local items = {}
	local getEntrySpacingAfter = data.getEntrySpacingAfter
	local renderEntry = data.renderEntry
	local v
	local entryOrder, childComponentTypes = getEntryOrder(data)
	for _, v2 in entryOrder do
		local config = data.configs[v2]
		local childComponentType = childComponentTypes[v2]
		table.insert(items, {
			key = `item{v2}_{childComponentType}`,
			spacingBefore = if getEntrySpacingAfter and v then getEntrySpacingAfter(v) else nil,
			zIndex = SduiVerticalFeedRules.getChildZIndex(config, v2),
			render = function()
				return renderEntry(config, v2, childComponentType)
			end,
		})
		v = v2
	end
	local footer = data.footer
	if footer ~= nil and v ~= nil then
		table.insert(items, {
			key = footer.key,
			spacingBefore = if getEntrySpacingAfter then getEntrySpacingAfter(v) else nil,
			render = footer.render,
		})
	end
	return {
		items = items,
		itemSpacing = data.itemSpacing,
	}
end

return {
	buildListContent = buildListContent,
	readRootProps = readRootProps,
}