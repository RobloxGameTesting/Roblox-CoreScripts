local RoduxPresence = script:FindFirstAncestor("RoduxPresence")
local parent = RoduxPresence.Parent
local Cryo = require(parent.Cryo)
local t = require(parent.t)

local Enums = require(RoduxPresence.Enums)

local PresenceModel = {}

function PresenceModel.new(p)
	assert(PresenceModel.isValid(p))

	PresenceModel.__index = PresenceModel

	setmetatable(p, PresenceModel)

	return p
end

function PresenceModel.mock(options)
	options = options or {}

	local presenceModel = PresenceModel.new({
		gameId = options.gameId or "Game-OoooOO-Id",
		invisibleModeExpiry = options.invisibleModeExpiry or "2061-01-01T00:00:00Z",
		lastLocation = options.lastLocation or "LastLocation",
		lastOnline = options.lastOnline or "LastOnline-OOOoOO",
		placeId = options.placeId or 123,
		rootPlaceId = options.rootPlaceId or 234,
		universeId = options.universeId or 345,
		userId = options.userId or 456,
		userPresenceType = options.userPresenceType or 0,
	})

	return presenceModel
end

function PresenceModel.format(value)
	return Cryo.Dictionary.join(value, {
		userPresenceType = Enums.PresenceType.fromRawValue(value.userPresenceType),
	})
end

PresenceModel.isValid = t.interface({
	gameId = t.optional(t.string),
	invisibleModeExpiry = t.optional(t.string),
	lastLocation = t.string,
	lastOnline = t.string,
	placeId = t.optional(t.union(t.numberPositive, t.string)),
	rootPlaceId = t.optional(t.union(t.numberPositive, t.string)),
	universeId = t.optional(t.union(t.numberPositive, t.string)),
	userId = t.union(t.numberPositive, t.string),
	userPresenceType = function(p): boolean
		return Enums.PresenceType.fromRawValue(p) ~= nil
	end,
})

return PresenceModel