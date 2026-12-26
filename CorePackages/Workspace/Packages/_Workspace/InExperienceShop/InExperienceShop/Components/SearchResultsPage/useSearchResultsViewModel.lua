local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)

local Constants = require(InExperienceShop.Constants)
local Types = require(InExperienceShop.Types)
local FFlagShopUseFuzzySearch = require(InExperienceShop.Flags.FFlagShopUseFuzzySearch)

local SearchResultsView = require(script.Parent.SearchResultsView)
local searchMatchers = require(script.Parent.searchMatchers)

local v = {}

local function compositeKey(item) -- 1 equivalent call inferred from this helper
	return item.id .. "|" .. tostring(item.itemType)
end

local function collectUniqueItems(sections)
	local set = {}
	local uniqueItems = {}
	for _, section in sections do
		for _, item in section.items do
			local key = compositeKey(item) -- inferred equivalent call
			if not set[key] then
				set[key] = true
				table.insert(uniqueItems, item)
			end
		end
	end
	return uniqueItems
end

local function computeState(committedQuery: string, len: number): string -- 1 equivalent call inferred from this helper
	if committedQuery == "" then
		return "hint"
	end
	if len == 0 then
		return "empty"
	end
	return "results"
end

local function useSearchResultsViewModel(props)
	local committedQuery = props.committedQuery
	local sections = props.sections

	local result = React.useMemo(function()
		if committedQuery == "" then
			return {}
		end
		local uniqueItems = collectUniqueItems(sections)

		local match
		if FFlagShopUseFuzzySearch then
			match = searchMatchers.fuzzyMatch
		else
			match = searchMatchers.substringMatch
		end
		return match(uniqueItems, committedQuery, Constants.MAX_SEARCH_RESULTS)
	end, { sections, committedQuery })

	local step = math.min(props.itemsPerRow, Constants.ITEMS_PER_SECTION)
	local itemsPerRow = props.itemsPerRow

	local rows = React.useMemo(function()
		if #result == 0 then
			return v
		end
		local result2 = {}
		for i = 1, #result, step do
			local v2 = {}
			table.move(result, i, math.min(i + step - 1, #result), 1, v2)
			table.insert(result2, v2)
		end
		return result2
	end, { result, step })

	local onItemActivated = props.onItemActivated

	local state = computeState(committedQuery, #rows) -- inferred equivalent call

	return {
		rows = rows,
		columnCount = itemsPerRow,
		onItemActivated = onItemActivated,
		LayoutOrder = props.LayoutOrder,
		state = state,
	}
end

return useSearchResultsViewModel