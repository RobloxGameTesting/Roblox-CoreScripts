local SduiCoreSystem = script:FindFirstAncestor("SduiCoreSystem")
local parent = SduiCoreSystem.Parent
local Signals = require(parent.Signals)

local buildDataBindingSourcesForTemplate = require(SduiCoreSystem.ClientBinding.buildDataBindingSourcesForTemplate)
local SduiBuilderTypes = require(SduiCoreSystem.SduiBuilderTypes)
local SduiClientBindingTypes = require(SduiCoreSystem.ClientBinding.SduiClientBindingTypes)
local SduiClientBindingBuilder = require(SduiCoreSystem.ClientBinding.SduiClientBindingBuilder)
local SduiListEntryNormalizer = require(SduiCoreSystem.ClientBinding.PropBuilder.SduiListEntryNormalizer)

local PropResultCategory = SduiClientBindingTypes.PropResultCategory

local v = {}

local function resolvePropToValue(p, p2, p3, p4, p5, p6) -- 1 equivalent call inferred from this helper
	if p == nil or p.kind == nil then
		return nil
	end
	local prop, v = SduiClientBindingBuilder.buildProp(p, p2, p3, p4, p5)
	if v == PropResultCategory.PropSignal and prop ~= nil then
		local result = prop(p6)
		return result and result.data
	end
	return prop
end

local function resolveOrderedIdentifiers(p, p2, p3, p4, p5, p6) -- 1 equivalent call inferred from this helper
	return resolvePropToValue(p, p3, p4, p5, p6, p2) -- inferred equivalent call
end

local function resolveItemSortRank(sortRankProp, item, template, p, p2, p3): number?
	if sortRankProp == nil or sortRankProp.kind == nil then
		return nil
	end

	local kind = template and template.kind
	local value = kind and kind.value

	local data = value and value.shared and value.shared.data
	local v2 = if typeof(item) == "table" then item else v
	local dataBindingSourcesForTemplate = buildDataBindingSourcesForTemplate(v2, data or v)

	local function sourcesGetter()
		return dataBindingSourcesForTemplate
	end
	local function itemInputGetter()
		return v2
	end

	local success, result = pcall(resolvePropToValue, sortRankProp, sourcesGetter, itemInputGetter, p, p2, p3)
	if not success then
		return nil
	end
	return tonumber(result)
end

local function compareEntryRank(a, b): boolean
	if a.rank == b.rank then
		return a.originalIndex < b.originalIndex
	end
	if a.rank == nil then
		return false
	end
	if b.rank == nil then
		return true
	end
	return a.rank < b.rank
end

local function applyOrder(entries, p, p2, p3, p4, p5, p6)
	local orderedIdentifiers = resolveOrderedIdentifiers(p, p2, p3, p4, p5, p6) -- inferred equivalent call
	if orderedIdentifiers then
		local entriesByIdentifier = {}
		for _, entry in entries do
			if entry.identifier then
				entriesByIdentifier[entry.identifier] = entry
			end
		end
		local entries2 = {}
		for _, orderedIdentifier in orderedIdentifiers do
			if entriesByIdentifier[orderedIdentifier] then
				table.insert(entries2, entriesByIdentifier[orderedIdentifier])
			end
		end
		entries = entries2
	end

	local found = false
	for _, entry in entries do
		if entry.sortRankProp ~= nil then
			found = true
			break
		end
	end
	if not found then
		return entries
	end

	local itemSortRanks = {}
	for k, entry in entries do
		if entry.template then
			itemSortRanks[k] = resolveItemSortRank(
				entry.sortRankProp,
				entry.item,
				entry.template,
				p5,
				p6,
				p2
			)
		end
	end

	local list = {}
	for originalIndex, entry in entries do
		table.insert(list, { entry = entry, rank = itemSortRanks[originalIndex], originalIndex = originalIndex })
	end
	table.sort(list, compareEntryRank)

	local entries2 = {}
	for _, item in list do
		table.insert(entries2, item.entry)
	end
	return entries2
end

return { applyOrder = applyOrder }