local GameFilters = script:FindFirstAncestor("GameFilters")

local parent = GameFilters.Parent
local ArgCheck = require(parent.ArgCheck)
local DiscoveryTypes = require(parent.DiscoveryTypes)
local FFlagLuaAppChartsFilterOptionTextTag = require(parent.SharedFlags).FFlagLuaAppChartsFilterOptionTextTag

local GameFilterModel = {}

function GameFilterModel.new()
	return {}
end

function GameFilterModel.mockFromExploreApi(filterId: string, selectedOptionDisplayName: string?)
	local gameFilterModel = GameFilterModel.fromExploreJsonData({
		filterId = filterId,
		filterType = "",
		filterDisplayName = "",
		filterOptions = {
			{
				optionId = filterId .. "_option",
				optionDisplayName = "",
				optionContextTag = if FFlagLuaAppChartsFilterOptionTextTag then filterId .. "_context" else nil,
			},
		},
		defaultOptionId = filterId .. "_option",
		selectedOptionId = filterId .. "_option",
		inactiveOptionIds = { filterId .. "_option" },
	})

	gameFilterModel.selectedOptionDisplayName = selectedOptionDisplayName or ""

	return gameFilterModel
end

function GameFilterModel.fromExploreJsonData(data)
	local gameFilterModel = GameFilterModel.new()

	gameFilterModel.filterId = data.filterId
	gameFilterModel.filterType = data.filterType
	gameFilterModel.filterDisplayName = data.filterDisplayName
	gameFilterModel.defaultOptionId = data.defaultOptionId
	gameFilterModel.selectedOptionId = data.selectedOptionId
	if data.inactiveOptionIds then
		local inactiveOptionIds = {}
		for _, inactiveOptionId in data.inactiveOptionIds do
			inactiveOptionIds[inactiveOptionId] = true
		end
		gameFilterModel.inactiveOptionIds = inactiveOptionIds
	end

	local filterOptions = {}

	for _, filterOption in ipairs(data.filterOptions) do
		local filterOption2 = {
			optionId = filterOption.optionId,
			optionDisplayName = filterOption.optionDisplayName,
			optionContextTag = if FFlagLuaAppChartsFilterOptionTextTag then filterOption.optionContextTag else nil,
		}

		table.insert(filterOptions, filterOption2)

		if filterOption.optionId == data.selectedOptionId then
			ArgCheck.assert(gameFilterModel.selectedOptionDisplayName == nil, "Multiple selected options found")

			gameFilterModel.selectedOptionDisplayName = filterOption.optionDisplayName
		end
	end

	gameFilterModel.filterOptions = filterOptions

	return gameFilterModel
end

return GameFilterModel