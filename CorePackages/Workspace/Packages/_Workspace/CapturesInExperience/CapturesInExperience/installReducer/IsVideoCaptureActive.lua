local Package = script.Parent.Parent
local parent = Package.Parent

local Rodux = require(parent.Rodux)

local VideoCaptureStarted = require(Package.Actions.VideoCaptureStarted)
local VideoCaptureStopped = require(Package.Actions.VideoCaptureStopped)

local CaptureTriggerType = require(Package.Enums.CaptureTriggerType)

local v = {
	status = false,
	triggerType = nil,
}

return Rodux.createReducer(v, {
	[VideoCaptureStarted.name] = function(_, p)
		return {
			status = true,
			triggerType = p.triggerType,
		}
	end,

	[VideoCaptureStopped.name] = function(_, p)
		return {
			status = false,
			triggerType = p.triggerType,
		}
	end,
})