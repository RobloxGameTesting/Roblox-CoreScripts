local RoduxSquads = script:FindFirstAncestor("RoduxSquads")
local parent = RoduxSquads.Parent

local SquadInviteeModel = require(script.Parent.SquadInviteeModel)
local SquadMemberModel = require(script.Parent.SquadMemberModel)
local SquadSelfPermissionsModel = require(script.Parent.SquadSelfPermissionsModel)

local Cryo = require(parent.Cryo)
local t = require(parent.t)

local FFlagEnableSquadRegroupExperimentation = require(parent.SharedFlags).FFlagEnableSquadRegroupExperimentation

local SquadModel = {}

function SquadModel.new(p)
	assert(SquadModel.isValid(p))

	SquadModel.__index = SquadModel

	setmetatable(p, SquadModel)

	return p
end

function tryGetSquadId(p)
	return p.groupUpId or p.squadId
end

function SquadModel.mock(options)
	options = options or {}

	local mapped = Cryo.List.map(options.members or { { userId = 1234 } }, function(member)
		return SquadMemberModel.mock(member)
	end)

	local mapped2 = Cryo.List.map(
		options.invitees or { { userId = 2345, invitedAtTimestampMs = 3333333 } },
		function(invitee)
			return SquadInviteeModel.mock(invitee)
		end
	)

	local v = {
		canSeeRegroupPromptToast = false,
		canSeeRegroupJoinButton = false,
	}

	local squadModel = SquadModel.new({
		squadId = tryGetSquadId(options) or "12345",
		initiatorId = options.initiatorId or 54321,
		createdAtTime = options.createdAtTime or "2024-07-19T21:02:47.777+00:00",
		updatedAtTime = options.updatedAtTime or "2024-07-19T21:02:47.777+00:00",
		deletedAtTime = options.deletedAtTime,
		parentChannelId = options.parentChannelId or "23456",
		members = mapped,
		invitees = mapped2,
		selfPermissions = if FFlagEnableSquadRegroupExperimentation then options.selfPermissions or v else nil,
	})

	return squadModel
end

function SquadModel.format(data)
	local mapped = Cryo.List.map(data.members, function(member)
		return SquadMemberModel.format(member)
	end)

	local mapped2 = Cryo.List.map(data.invitees, function(invitee)
		return SquadInviteeModel.format(invitee)
	end)

	local squadModel = SquadModel.new({
		createdAtTime = data.createdAtTime,
		deletedAtTime = data.deletedAtTime,
		initiatorId = data.initiatorId,
		invitees = mapped2,
		members = mapped,
		parentChannelId = data.parentChannelId,
		squadId = tryGetSquadId(data),
		updatedAtTime = data.updatedAtTime,
		selfPermissions = if FFlagEnableSquadRegroupExperimentation then data.selfPermissions else nil,
	})

	return squadModel
end

SquadModel.isValid = t.strictInterface({
	createdAtTime = t.string,
	deletedAtTime = t.optional(t.string),
	initiatorId = t.number,
	invitees = t.array(SquadInviteeModel.isValid),
	members = t.array(SquadMemberModel.isValid),
	parentChannelId = t.string,
	squadId = t.string,
	updatedAtTime = t.string,
	selfPermissions =
		if FFlagEnableSquadRegroupExperimentation then t.optional(SquadSelfPermissionsModel.isValid) else t.none,
})

return SquadModel