local Package = script.Parent.Parent
local parent = Package.Parent

local Rodux = require(parent.Rodux)

local CapturesCoreGuiDisabled = require(Package.Actions.CapturesCoreGuiDisabled)
local CapturesCoreGuiEnabled = require(Package.Actions.CapturesCoreGuiEnabled)

return Rodux.createReducer(true, {
	[CapturesCoreGuiDisabled.name] = function(_: boolean, _): boolean
		return false
	end,

	[CapturesCoreGuiEnabled.name] = function(_: boolean, _): boolean
		return true
	end,
})