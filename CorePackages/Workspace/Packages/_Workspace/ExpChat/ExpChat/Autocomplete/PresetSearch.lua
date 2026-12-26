local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint = require(parent.SharedFlags).EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint

local createPresetChatStore = require(ExpChat.Stores.GetPresetChatStore.createPresetChatStore)
local Constants = require(ExpChat.PresetChat.Constants)

local searchMode = {
	Substring = 0,
	WordStart = 1,
}

local lastCategoryGroups
local flattened

local function flatten(categoryGroups)
	local values = {}
	local lowerValues = {}
	local presetIdByValue = {}

	for _, categoryGroup in categoryGroups do
		for _, category in categoryGroup.categories do
			for _, v in if EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint then category.contents else category.messages do
				if EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint and v.kind == "Emoji" then
					continue
				end

				local text
				if EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint then
					text = v.text
				else
					text = v.value
				end

				if presetIdByValue[text] == nil then
					presetIdByValue[text] = v.presetId
					table.insert(values, text)
					table.insert(lowerValues, string.lower(text))
				end
			end
		end
	end

	return {
		values = values,
		lowerValues = lowerValues,
		presetIdByValue = presetIdByValue,
	}
end

local function getCatalog(data)
	if not data.getIsEnabled(false) or data.getAccessLevel(false) ~= Constants.AccessLevel.Enabled then
		return nil
	end

	local categoryGroups = data.getCategoryGroups(false)
	if flattened == nil or lastCategoryGroups ~= categoryGroups then
		lastCategoryGroups = categoryGroups
		flattened = flatten(categoryGroups)
	end

	return flattened
end

local function getRank(text: string, pattern: string): number?
	local start = string.find(text, pattern, 1, true)
	if start == nil then
		return nil
	end
	if start == 1 then
		return 1
	end

	if string.match(string.sub(text, start - 1, start - 1), "%w") == nil then
		return 2
	end
	return 3
end

local function getWordStartRank(text: string, pattern: string): number?
	local start = string.find(text, pattern, 1, true)
	while start ~= nil do
		if start == 1 then
			return 1
		end
		if string.match(string.sub(text, start - 1, start - 1), "%w") == nil then
			return 2
		end
		start = string.find(text, pattern, start + 1, true)
	end

	return nil
end

local function findMatchingPresets(data, text: string, p)
	local minQueryLength = if p and p.minQueryLength then p.minQueryLength else 2

	if minQueryLength > (utf8.len(text) or #text) then
		return {}
	end

	local presetCooldownEndsAt = data.getPresetCooldownEndsAt(false)
	if presetCooldownEndsAt ~= nil and os.clock() < presetCooldownEndsAt then
		return {}
	end

	local catalog = getCatalog(data)
	if catalog == nil then
		return {}
	end

	local text2 = string.lower(text)
	local rank = if p and p.mode == searchMode.WordStart then getWordStartRank else getRank
	local list = {}
	for index, lowerValue in catalog.lowerValues do
		local rank2 = rank(lowerValue, text2)
		if rank2 ~= nil then
			table.insert(list, { rank = rank2, index = index })
		end
	end

	table.sort(list, function(a, b): boolean
		if a.rank ~= b.rank then
			return a.rank < b.rank
		end
		return a.index < b.index
	end)

	local result = table.create(#list)
	for _, item in list do
		table.insert(result, catalog.values[item.index])
	end

	return result
end

local function getPresetIdForValue(data, key: string)
	local catalog = getCatalog(data)
	if catalog == nil then
		return nil
	end

	return catalog.presetIdByValue[key]
end

return {
	MIN_QUERY_LENGTH = 2,
	SearchMode = searchMode,
	findMatchingPresets = findMatchingPresets,
	getPresetIdForValue = getPresetIdForValue,
}