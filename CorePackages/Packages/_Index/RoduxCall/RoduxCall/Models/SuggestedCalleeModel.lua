local RoduxCall = script:FindFirstAncestor("RoduxCall")
local parent = RoduxCall.Parent
local t = require(parent.t)
local Cryo = require(parent.Cryo)
local Enums = require(RoduxCall.Enums)

local SuggestedCalleeModel = {}

function SuggestedCalleeModel.new(p)
	assert(SuggestedCalleeModel.isValid(p))

	SuggestedCalleeModel.__index = SuggestedCalleeModel

	setmetatable(p, SuggestedCalleeModel)

	return p
end

function SuggestedCalleeModel.mock(options)
	options = options or {}

	local suggestedCalleeModel = SuggestedCalleeModel.new({
		userId = options.userId or 12345,
		userPresenceType = options.userPresenceType or "Offline",
		lastLocation = "",
	})

	return suggestedCalleeModel
end

function SuggestedCalleeModel.format(value)
	return Cryo.Dictionary.join(value, {
		userPresenceType = Enums.PresenceType[value.userPresenceType],
	})
end

SuggestedCalleeModel.isValid = t.strictInterface({
	userId = t.number,
	userPresenceType = function(key): boolean
		return Enums.PresenceType[key] ~= nil
	end,
	lastLocation = t.string,
})

return SuggestedCalleeModel