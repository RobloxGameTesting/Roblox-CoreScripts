local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local FFlagSduiErrorPaths = require(SduiCoreSystem.Parent.SharedFlags).FFlagSduiErrorPaths

local SduiClientBindingTypes = require(SduiCoreSystem.ClientBinding.SduiClientBindingTypes)

local function tryResolveTemplatePair(roblox_component: string?, inline_component, p) -- 4 equivalent calls inferred from this helper
	if inline_component ~= nil then
		return inline_component, true, nil
	end
	if roblox_component and roblox_component ~= "" then
		local template = p.getTemplateForRobloxComponent(roblox_component)
		if template then
			return template, false, if FFlagSduiErrorPaths then roblox_component else nil
		end
	end
	return nil, false, nil
end

local function resolveItemOverrides(items, p)
	if items == nil or next(items) == nil then
		return nil
	end
	local result = {}

	for k, item in items do
		local templatePair, isInline, v = tryResolveTemplatePair(item.roblox_component, item.inline_component, p) -- inferred equivalent call
		result[k] = {
			template = templatePair,
			isInline = isInline,
			robloxComponent = if FFlagSduiErrorPaths then v else nil,
			inputs = item.inputs,
			sortRankProp = item.sort_rank,
		}
	end
	return result
end

local function pickTemplate(item, itemOverride, p, flag: boolean, p2: string?, p3) -- 1 equivalent call inferred from this helper
	local templatePair, v, v2 = tryResolveTemplatePair( -- inferred equivalent call
		if typeof(item) == "table" then item.roblox_component else nil,
		if typeof(item) == "table" then item.inline_component else nil,
		p3
	)
	if templatePair then
		return templatePair, v, if FFlagSduiErrorPaths then v2 else nil
	end
	if itemOverride and itemOverride.template then
		return
			itemOverride.template,
			itemOverride.isInline,
			if FFlagSduiErrorPaths then itemOverride.robloxComponent else nil
	end
	return p, flag, if FFlagSduiErrorPaths then p2 else nil
end

local function resolveDefaultTemplate(p, p2) -- 2 equivalent calls inferred from this helper
	if p == nil then
		return nil, false, nil
	end
	return tryResolveTemplatePair(p.roblox_component, p.inline_component, p2)
end

local function normalizeLiteralItems(items, data, p)
	local inputs = if data then data.inputs else nil
	local sort_rank = if data then data.sort_rank else nil
	local v, v2, v3

	if data == nil then
		v, v2, v3 = resolveDefaultTemplate(nil) -- inferred equivalent call
	else
		v, v2, v3 = tryResolveTemplatePair(data.roblox_component, data.inline_component, p) -- inferred equivalent call
	end

	local literalItems = {}
	for _, item in items do
		local identifier = item.identifier
		if identifier == "" then
			identifier = nil
		end
		local template, isInline, v4 = pickTemplate(item, nil, v, v2, if FFlagSduiErrorPaths then v3 else nil, p) -- inferred equivalent call
		table.insert(literalItems, {
			item = item,
			identifier = identifier,
			sourceMode = "literal",
			inputs = item.inputs or inputs,
			template = template,
			isInline = isInline,
			robloxComponent = if FFlagSduiErrorPaths then v4 else nil,
			sortRankProp = item.sort_rank or sort_rank,
		})
	end
	return literalItems
end

local function buildBoundEntry(
	item,
	identifier: string?,
	p,
	flag: boolean,
	p2: string?,
	inputs,
	sort_rank,
	itemOverrides,
	p3
)
	local itemOverride = if itemOverrides and identifier then itemOverrides[identifier] else nil
	local template, isInline, v = pickTemplate(
		item,
		itemOverride,
		p,
		flag,
		if FFlagSduiErrorPaths then p2 else nil,
		p3
	)
	local sort_rank2 = if typeof(item) == "table" then item.sort_rank else nil
	return {
		item = item,
		identifier = identifier,
		sourceMode = "data",
		inputs = itemOverride and itemOverride.inputs or inputs,
		template = template,
		isInline = isInline,
		robloxComponent = if FFlagSduiErrorPaths then v else nil,
		sortRankProp = sort_rank2 or itemOverride and itemOverride.sortRankProp or sort_rank,
	}
end

local function normalizeBoundData(list, data, items, p)
	if typeof(list) ~= "table" then
		return {}
	end

	local inputs = if data then data.inputs else nil
	local sort_rank = if data then data.sort_rank else nil
	local v, v2, v3

	if data == nil then
		v, v2, v3 = resolveDefaultTemplate(nil) -- inferred equivalent call
	else
		v, v2, v3 = tryResolveTemplatePair(data.roblox_component, data.inline_component, p) -- inferred equivalent call
	end

	local itemOverrides = resolveItemOverrides(items, p)
	local boundEntries = {}

	local flag = list[1] ~= nil or next(list) == nil
	if flag then
		for _, item in list do
			local identifier = if typeof(item) == "table" then item.identifier else nil
			if identifier == "" then
				identifier = nil
			end
			table.insert(boundEntries, buildBoundEntry(
				item,
				identifier,
				v,
				v2,
				if FFlagSduiErrorPaths then v3 else nil,
				inputs,
				sort_rank,
				itemOverrides,
				p
			))
		end
	else
		for k, item in list do
			table.insert(boundEntries, buildBoundEntry(
				item,
				tostring(k),
				v,
				v2,
				if FFlagSduiErrorPaths then v3 else nil,
				inputs,
				sort_rank,
				itemOverrides,
				p
			))
		end
	end

	return boundEntries
end

return {
	normalizeLiteralItems = normalizeLiteralItems,
	normalizeBoundData = normalizeBoundData,
}