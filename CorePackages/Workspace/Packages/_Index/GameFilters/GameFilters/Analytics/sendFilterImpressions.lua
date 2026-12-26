local GameFilters = script:FindFirstAncestor("GameFilters")

local parent = GameFilters.Parent
local ArgCheck = require(parent.ArgCheck)
local DiscoveryTypes = require(parent.DiscoveryTypes)

local filterImpressionsEvent = require(GameFilters.Analytics.filterImpressionsEvent)
local getOptionContextTag = require(GameFilters.Analytics.getOptionContextTag)

local FFlagLuaAppChartsFilterOptionTextTag = require(parent.SharedFlags).FFlagLuaAppChartsFilterOptionTextTag

local function sendFilterImpressions(p, list, list2, p2: string, data)
	if not p then
		return
	end

	if not list or #list == 0 then
		return
	end

	if not list2 or #list2 == 0 then
		return
	end

	local state = {
		gameSetTypeId = data.gameSetTypeId,
		gameSetTargetId = data.gameSetTargetId,
		sortPos = data.sortPos,
	}

	local list3 = {}
	local filterIds = {}
	local selectedOptionIds = {}
	local list4 = if FFlagLuaAppChartsFilterOptionTextTag then {} else nil

	for _, item in list do
		local item2 = list2[item]

		if not item2 then
			continue
		end

		table.insert(list3, item)
		table.insert(filterIds, item2.filterId)
		table.insert(selectedOptionIds, item2.selectedOptionId)
		if FFlagLuaAppChartsFilterOptionTextTag then
			table.insert(list4, getOptionContextTag(item2, item2.selectedOptionId) or "0")
		end
	end

	local len = #filterIds
	ArgCheck.assert(len == #list3)
	ArgCheck.assert(len == #selectedOptionIds)
	if FFlagLuaAppChartsFilterOptionTextTag then
		ArgCheck.assert(len == #list4)
	end

	state.absPositions = table.concat(list3, ",")
	state.filterIds = table.concat(filterIds, ",")
	state.selectedOptionIds = table.concat(selectedOptionIds, ",")
	state.selectedOptionContextTags = if FFlagLuaAppChartsFilterOptionTextTag then table.concat(list4, ",") else nil

	filterImpressionsEvent(p, p2, state)
end

return sendFilterImpressions