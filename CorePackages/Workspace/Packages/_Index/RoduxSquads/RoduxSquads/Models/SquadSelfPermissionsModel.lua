local RoduxSquads = script:FindFirstAncestor("RoduxSquads")
local parent = RoduxSquads.Parent

local t = require(parent.t)

local SquadSelfPermissionsModel = {}

function SquadSelfPermissionsModel.new(p)
	assert(SquadSelfPermissionsModel.isValid(p))

	SquadSelfPermissionsModel.__index = SquadSelfPermissionsModel

	setmetatable(p, SquadSelfPermissionsModel)

	return p
end

function SquadSelfPermissionsModel.mock(options)
	options = options or {}

	local squadSelfPermissionsModel = SquadSelfPermissionsModel.new({
		canSeeRegroupPromptToast = options.canSeeRegroupPromptToast or false,
		canSeeRegroupJoinButton = options.canSeeRegroupJoinButton or false,
	})

	return squadSelfPermissionsModel
end

function SquadSelfPermissionsModel.format(value)
	local squadSelfPermissionsModel = SquadSelfPermissionsModel.new({
		canSeeRegroupPromptToast = value.canSeeRegroupPromptToast,
		canSeeRegroupJoinButton = value.canSeeRegroupJoinButton,
	})

	return squadSelfPermissionsModel
end

SquadSelfPermissionsModel.isValid = t.interface({
	canSeeRegroupPromptToast = t.boolean,
	canSeeRegroupJoinButton = t.boolean,
})

return SquadSelfPermissionsModel