local RoduxSquads = script:FindFirstAncestor("RoduxSquads")
local parent = RoduxSquads.Parent

local t = require(parent.t)

local SquadInviteeModel = {}

function SquadInviteeModel.new(p)
	assert(SquadInviteeModel.isValid(p))

	SquadInviteeModel.__index = SquadInviteeModel

	setmetatable(p, SquadInviteeModel)

	return p
end

function SquadInviteeModel.mock(options)
	options = options or {}

	local squadInviteeModel = SquadInviteeModel.new({
		invitedAtTimestampMs = options.invitedAtTimestampMs or 333333,
		userId = options.userId or 11111111,
	})

	return squadInviteeModel
end

function SquadInviteeModel.format(value)
	local squadInviteeModel = SquadInviteeModel.new({
		invitedAtTimestampMs = value.invitedAtTimestampMs,
		userId = value.userId,
	})

	return squadInviteeModel
end

SquadInviteeModel.isValid = t.interface({
	invitedAtTimestampMs = t.number,
	userId = t.number,
})

return SquadInviteeModel