local RoduxCall = script:FindFirstAncestor("RoduxCall")
local parent = RoduxCall.Parent

local Status = require(RoduxCall.Enums).Status

local t = require(parent.t)

local CallStateModel = {}

function CallStateModel.new(p)
	assert(CallStateModel.isValid(p))

	CallStateModel.__index = CallStateModel

	setmetatable(p, CallStateModel)

	return p
end

function CallStateModel.mock(options)
	options = options or {}

	local callStateModel = CallStateModel.new({
		status = options.status or Status.Active,
		callerId = options.callerId or 123,
		calleeId = options.calleeId or 456,
		placeId = options.placeId or 789,
		reservedServerAccessCode = options.reservedServerAccessCode or nil,
		callId = options.callId or nil,
		callerCombinedName = options.callerCombinedName or nil,
		calleeCombinedName = options.calleeCombinedName or nil,
		instanceId = options.instanceId or nil,
		createdUtc = options.createdUtc or 0,
		activeUtc = options.activeUtc or 0,
	})

	return callStateModel
end

function CallStateModel.format(data)
	local callStateModel = CallStateModel.new({
		status = data.status,
		callerId = data.callerId,
		calleeId = data.calleeId,
		placeId = data.placeId,
		reservedServerAccessCode = data.reservedServerAccessCode,
		callId = data.callId,
		callerCombinedName = data.callerCombinedName,
		calleeCombinedName = data.calleeCombinedName,
		instanceId = data.instanceId,
		createdUtc = data.createdUtc,
		activeUtc = data.activeUtc,
	})

	return callStateModel
end

CallStateModel.isValid = t.strictInterface({
	status = t.string,
	callerId = t.optional(t.number),
	calleeId = t.optional(t.number),
	placeId = t.optional(t.number),
	reservedServerAccessCode = t.optional(t.string),
	callId = t.optional(t.string),
	callerCombinedName = t.optional(t.string),
	calleeCombinedName = t.optional(t.string),
	instanceId = t.optional(t.string),
	createdUtc = t.optional(t.number),
	activeUtc = t.optional(t.number),
})

return CallStateModel