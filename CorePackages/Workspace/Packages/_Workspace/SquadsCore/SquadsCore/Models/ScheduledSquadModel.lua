local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local t = require(parent.t)

local ScheduledSquadModel = {}

function ScheduledSquadModel.new(p)
	assert(ScheduledSquadModel.isValid(p))

	ScheduledSquadModel.__index = ScheduledSquadModel

	setmetatable(p, ScheduledSquadModel)

	return p
end

function ScheduledSquadModel.mock(options)
	options = options or {}

	local scheduledSquadModel = ScheduledSquadModel.new({
		createdAtTime = options.createdAtTime or "2025-07-02T18:00:00Z",
		initiatorId = options.initiatorId or 54321,
		parentChannelId = options.parentChannelId or "23456",
		scheduledGroupUpId = options.scheduledGroupUpId or 12345,
		startTime = options.startTime or "2500-07-02T18:00:00Z",
		subscribers = options.subscribers or { { userId = 12345 } },
		title = options.title or "Cool Test Scheduled Party",
		updatedAtTime = options.updatedAtTime or "2025-07-02T18:00:00Z",
	})

	return scheduledSquadModel
end

function ScheduledSquadModel.format(value)
	local scheduledSquadModel = ScheduledSquadModel.new({
		createdAtTime = value.scheduledGroupUp.createdAtTime,
		initiatorId = value.scheduledGroupUp.initiatorId,
		parentChannelId = value.scheduledGroupUp.parentChannelId,
		scheduledGroupUpId = value.scheduledGroupUp.scheduledGroupUpId,
		startTime = value.scheduledGroupUp.startTime,
		subscribers = value.scheduledGroupUp.subscribers,
		title = value.scheduledGroupUp.title,
		updatedAtTime = value.scheduledGroupUp.updatedAtTime,
	})

	return scheduledSquadModel
end

ScheduledSquadModel.isValid = t.strictInterface({
	createdAtTime = t.string,
	initiatorId = t.number,
	parentChannelId = t.string,
	scheduledGroupUpId = t.number,
	startTime = t.string,
	subscribers = t.array(t.strictInterface({ userId = t.number })),
	title = t.string,
	updatedAtTime = t.string,
})

return ScheduledSquadModel