local parent = script:FindFirstAncestor("RoduxGames").Parent
local t = require(parent.t)
local CreatorModel = require(script.Parent.CreatorModel)

local GameModel = {}

function GameModel.new(p)
	assert(GameModel.isValid(p))

	GameModel.__index = GameModel

	setmetatable(p, GameModel)

	return p
end

function GameModel.mock(options)
	options = options or {}

	local gameModel = GameModel.new({
		experienceId = options.experienceId or "experienceId",
		name = options.name or "name",
		description = options.description or "description",
		price = options.price or 666,
		rootPlaceId = options.rootPlaceId or "rootPlaceId",
		creator = CreatorModel.mock(options.creator),
		maxPlayers = options.maxPlayers or 6,
		playing = options.playing or 1000,
	})

	return gameModel
end

function GameModel.format(data)
	local gameModel = GameModel.new({
		experienceId = tostring(data.id),
		name = data.name,
		description = data.description or "",
		price = data.price or 0,
		rootPlaceId = tostring(data.rootPlaceId),
		creator = CreatorModel.format(data.creator),
		maxPlayers = data.maxPlayers,
		playing = data.playing,
	})

	return gameModel
end

GameModel.isValid = t.strictInterface({
	experienceId = t.string,
	name = t.string,
	description = t.string,
	price = t.number,
	rootPlaceId = t.string,
	creator = CreatorModel.isValid,
	maxPlayers = t.number,
	playing = t.number,
})

return GameModel