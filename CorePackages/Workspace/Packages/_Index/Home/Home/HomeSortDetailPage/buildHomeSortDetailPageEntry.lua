local Home = script:FindFirstAncestor("Home")
local parent = Home.Parent

local SduiSharedUtilities = require(parent.SduiSharedUtilities)

local HomeConstants = require(Home.HomeConstants)
local HomeSortDetailConstants = require(Home.HomeSortDetailPage.HomeSortDetailConstants)
local isHomeSortDetailSortIncluded = require(Home.HomeSortDetailPage.isHomeSortDetailSortIncluded)

local function readSortInputData(input) -- 2 equivalent calls inferred from this helper
	if typeof(input) ~= "table" then
		return nil
	end
	local input_data = input.input_data
	local kind = if typeof(input_data) == "table" then input_data.kind else nil
	if typeof(kind) ~= "table" or typeof(kind.value) ~= "table" then
		return nil
	end
	return kind.value
end

local function readSortInputDataType(input) -- 1 equivalent call inferred from this helper
	local input_data = if typeof(input) == "table" then input.input_data else nil
	local kind = if typeof(input_data) == "table" then input_data.kind else nil
	return if typeof(kind) == "table" and typeof(kind.type) == "string" then kind.type else nil
end

local function matchesSort(p, p2: string) -- 2 equivalent calls inferred from this helper
	local sortInputData = readSortInputData(p) -- inferred equivalent call
	local sort_id = if sortInputData then tostring(sortInputData.sort_id) else nil
	return sort_id ~= nil
		and sort_id ~= ""
		and isHomeSortDetailSortIncluded(sort_id, readSortInputDataType(p)) -- inferred equivalent call
		and sort_id == p2
end

local function findFeedEntry(entry_order, entry_map, p: string, key: number?)
	if key ~= nil and key >= 1 and key % 1 == 0 then
		local item = entry_order[key]
		local v = if item ~= nil then entry_map[item] else nil
		if matchesSort(v, p) then -- inferred equivalent call
			return item, v
		end
	end

	for _, item in entry_order do
		local entry = entry_map[item]
		if matchesSort(entry, p) then -- inferred equivalent call
			return item, entry
		end
	end

	return nil
end

local function selectHomeSortDetailFeedEntry(homeInputData, p: string, p2: number?)
	if typeof(homeInputData) ~= "table" then
		return nil
	end
	local entry_order = homeInputData.entry_order
	local entry_map = homeInputData.entry_map
	if typeof(entry_order) ~= "table" or typeof(entry_map) ~= "table" then
		return nil
	end

	local feedEntry, feedEntry2 = findFeedEntry(entry_order, entry_map, p, p2)
	if feedEntry == nil or feedEntry2 == nil then
		return nil
	end
	local roblox_component = feedEntry2.roblox_component
	if typeof(roblox_component) ~= "string" or roblox_component == "" then
		return nil
	end
	local inputData = readSortInputData(feedEntry2) -- inferred equivalent call
	if inputData == nil then
		return nil
	end

	return {
		identifier = feedEntry,
		feedEntry = feedEntry2,
		inputData = inputData,
		contentPools = homeInputData.content_pools or {},
	}
end

local function buildVerticalFeedInputData(homeSortDetailFeedEntry)
	local clone = table.clone(homeSortDetailFeedEntry.inputData)
	clone.entry_order = {
		HomeSortDetailConstants.DropDownIdentifier,
		homeSortDetailFeedEntry.identifier,
	}
	clone.entry_map = {
		[HomeSortDetailConstants.DropDownIdentifier] = {
			roblox_component = HomeSortDetailConstants.DropDownRobloxComponent,
		},
		[homeSortDetailFeedEntry.identifier] = homeSortDetailFeedEntry.feedEntry,
	}
	clone.content_pools = homeSortDetailFeedEntry.contentPools
	return clone
end

local function getHomeInputData(sduiApiStore, p) -- 2 equivalent calls inferred from this helper
	local inputData = sduiApiStore.getInputData(HomeConstants.ConfigKey, HomeConstants.ContentIdentifier, p)
	if inputData ~= nil then
		return inputData
	end
	return sduiApiStore.getInputData(HomeConstants.ConfigKey, nil, p)
end

local function buildHomeSortDetailPageEntry(kind: string, p: number?)
	if kind == "" then
		return nil
	end

	local sduiApiStore = SduiSharedUtilities.getSduiApiStore()
	local homeSortDetailFeedEntry = selectHomeSortDetailFeedEntry(getHomeInputData(sduiApiStore), kind, p) -- inferred equivalent call
	if homeSortDetailFeedEntry == nil then
		return nil
	end

	return {
		robloxComponentType = HomeSortDetailConstants.RobloxComponent,
		identifier = HomeSortDetailConstants.Identifier,
		componentInputDataGetter = function(input)
			local homeSortDetailFeedEntry = selectHomeSortDetailFeedEntry(
				getHomeInputData(sduiApiStore, input), -- inferred equivalent call
				kind,
				p
			)
			return if homeSortDetailFeedEntry then buildVerticalFeedInputData(homeSortDetailFeedEntry) else {}
		end,
	}
end

return buildHomeSortDetailPageEntry