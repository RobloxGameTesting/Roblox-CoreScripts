local RoduxGames = script:FindFirstAncestor("RoduxGames")
local parent = RoduxGames.Parent

local t = require(parent.t)

local GameMediaModel = {}

function GameMediaModel.new(p)
	assert(GameMediaModel.isValid(p))

	GameMediaModel.__index = GameMediaModel

	setmetatable(p, GameMediaModel)

	return p
end

function GameMediaModel.mock(options)
	options = options or {}

	local gameMediaModel = GameMediaModel.new({
		assetTypeId = options.assetTypeId or 1,
		assetType = options.assetType or "Image",
		imageId = options.imageId or 1234567890,
		approved = options.approved or false,
	})

	return gameMediaModel
end

function GameMediaModel.format(data)
	local gameMediaModel = GameMediaModel.new({
		assetTypeId = data.assetTypeId,
		assetType = data.assetType,
		imageId = data.imageId,
		videoHash = data.videoHash,
		videoTitle = data.videoTitle,
		approved = if data.approved then data.approved else false,
		altText = data.altText,
	})

	return gameMediaModel
end

GameMediaModel.isValid = t.strictInterface({
	assetTypeId = t.optional(t.number),
	assetType = t.string,
	imageId = t.optional(t.number),
	videoHash = t.optional(t.string),
	videoTitle = t.optional(t.string),
	approved = t.boolean,
	altText = t.optional(t.string),
})

return GameMediaModel