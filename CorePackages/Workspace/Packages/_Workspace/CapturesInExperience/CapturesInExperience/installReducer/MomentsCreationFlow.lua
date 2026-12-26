local Package = script.Parent.Parent
local parent = Package.Parent

local Cryo = require(parent.Cryo)
local Rodux = require(parent.Rodux)

local Types = require(Package.Types)

local MomentsCreationFlowClosed = require(Package.Actions.MomentsCreationFlowClosed)
local MomentsCreationFlowOpened = require(Package.Actions.MomentsCreationFlowOpened)

local v = {
	IsOpen = false,
	Capture = nil,
	SessionId = nil,
}

return Rodux.createReducer(v, {
	[MomentsCreationFlowOpened.name] = function(p, p2)
		return Cryo.Dictionary.join(p, {
			IsOpen = true,
			Capture = p2.capture,
			SessionId = p2.sessionId,
		})
	end,

	[MomentsCreationFlowClosed.name] = function(_, _)
		return v
	end,
})