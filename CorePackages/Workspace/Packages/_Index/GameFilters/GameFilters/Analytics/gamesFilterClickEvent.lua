local GameFilters = script:FindFirstAncestor("GameFilters")

local parent = GameFilters.Parent
local AppPage = require(parent.RobloxAppEnums).AppPage

local mutedError = require(parent.Loggers).mutedError
local t = require(parent.t)

local FFlagLuaAppChartsFilterOptionTextTag = require(parent.SharedFlags).FFlagLuaAppChartsFilterOptionTextTag

local strictInterface = t.strictInterface({
	buttonName = t.string,
	filterId = t.string,
	selectedOptionId = t.string,
	previousOptionId = t.optional(t.string),
	selectedOptionContextTag = if FFlagLuaAppChartsFilterOptionTextTag then t.optional(t.string) else nil,
	previousOptionContextTag = if FFlagLuaAppChartsFilterOptionTextTag then t.optional(t.string) else nil,
	gameSetTypeId = t.string,
	gameSetTargetId = t.optional(t.number),
	sortPos = t.number,
	isActive = t.optional(t.boolean),
})

local dict = { [AppPage.Games] = strictInterface }

local function gamesFilterClickEvent(object, key, p)
	local fn = dict[key]

	if fn then
		local success, result = fn(p)

		if not success then
			mutedError(result)
		end
	else
		mutedError(
			string.format(
				"Missing interface for eventContext %s to type check gamesFilterClick event parameters",
				key
			)
		)
	end

	object:sendEventDeferred(key, "gamesFilterClick", p)
end

return gamesFilterClickEvent