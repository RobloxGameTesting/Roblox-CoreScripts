local Package = script.Parent.Parent
local parent = Package.Parent

local Rodux = require(parent.Rodux)

local CapturesActivated = require(Package.Actions.CapturesActivated)
local CapturesDeactivated = require(Package.Actions.CapturesDeactivated)

return Rodux.createReducer(false, {
	[CapturesActivated.name] = function(_: boolean, _): boolean
		return true
	end,

	[CapturesDeactivated.name] = function(_: boolean, _): boolean
		return false
	end,
})