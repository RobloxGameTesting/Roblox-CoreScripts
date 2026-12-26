local RoduxGames = script:FindFirstAncestor("RoduxGames")
local parent = RoduxGames.Parent

local t = require(parent.t)
local CreatorType = require(RoduxGames.Enums).CreatorType

local CreatorModel = {}

function CreatorModel.new(p)
	assert(CreatorModel.isValid(p))

	CreatorModel.__index = CreatorModel

	setmetatable(p, CreatorModel)

	return p
end

function CreatorModel.mock(options)
	options = options or {}

	local creatorModel = CreatorModel.new({
		creatorId = options.creatorId or "creatorId",
		creatorName = options.creatorName or "creatorName",
		creatorType = options.creatorType or CreatorType.User,
	})

	return creatorModel
end

function CreatorModel.format(data)
	local creatorModel = CreatorModel.new({
		creatorId = tostring(data.id),
		creatorName = data.name,
		creatorType = CreatorType.fromRawValue(data.type),
	})

	return creatorModel
end

CreatorModel.isValid = t.strictInterface({
	creatorId = t.string,
	creatorName = t.string,
	creatorType = t.userdata,
})

return CreatorModel