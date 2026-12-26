local Package = script.Parent.Parent
local parent = Package.Parent

local Rodux = require(parent.Rodux)

local OverlayActivated = require(Package.Actions.OverlayActivated)
local OverlayDeactivated = require(Package.Actions.OverlayDeactivated)

return Rodux.createReducer(false, {
	[OverlayActivated.name] = function(_: boolean, _): boolean
		return true
	end,

	[OverlayDeactivated.name] = function(_: boolean, _): boolean
		return false
	end,
})