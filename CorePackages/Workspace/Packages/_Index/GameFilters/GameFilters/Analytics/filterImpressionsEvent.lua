local GameFilters = script:FindFirstAncestor("GameFilters")

local parent = GameFilters.Parent
local AppPage = require(parent.RobloxAppEnums).AppPage

local mutedError = require(parent.Loggers).mutedError
local t = require(parent.t)

local FFlagLuaAppChartsFilterOptionTextTag = require(parent.SharedFlags).FFlagLuaAppChartsFilterOptionTextTag

local strictInterface = t.strictInterface({
	absPositions = t.string,
	filterIds = t.string,
	selectedOptionIds = t.string,
	selectedOptionContextTags = if FFlagLuaAppChartsFilterOptionTextTag then t.optional(t.string) else nil,
	gameSetTypeId = t.string,
	gameSetTargetId = t.optional(t.number),
	sortPos = t.number,
})

local dict = { [AppPage.Games] = strictInterface }

local function filterImpressionsEvent(object, key, p)
	local fn = dict[key]

	if fn then
		local success, result = fn(p)

		if not success then
			mutedError(result)
		end
	else
		mutedError(
			string.format(
				"Missing interface for eventContext %s to type check filterImpressions event parameters",
				key
			)
		)
	end

	object:sendEventDeferred(key, "filterImpressions", p)
end

return filterImpressionsEvent