local RoduxSquads = script:FindFirstAncestor("RoduxSquads")
local parent = RoduxSquads.Parent

local t = require(parent.t)

local SquadMemberModel = {}

function SquadMemberModel.new(p)
	assert(SquadMemberModel.isValid(p))

	SquadMemberModel.__index = SquadMemberModel

	setmetatable(p, SquadMemberModel)

	return p
end

function SquadMemberModel.mock(options)
	options = options or {}

	local squadMemberModel = SquadMemberModel.new({
		userId = options.userId or 1234,
		partyVoiceEligible = options.partyVoiceEligible or false,
	})

	return squadMemberModel
end

function SquadMemberModel.format(value)
	local squadMemberModel = SquadMemberModel.new({
		userId = value.userId,
		partyVoiceEligible = value.partyVoiceEligible,
	})

	return squadMemberModel
end

SquadMemberModel.isValid = t.interface({
	userId = t.number,
	partyVoiceEligible = t.optional(t.boolean),
})

return SquadMemberModel