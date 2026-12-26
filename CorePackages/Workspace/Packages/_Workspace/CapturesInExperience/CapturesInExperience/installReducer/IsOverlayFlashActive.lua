local Package = script.Parent.Parent
local parent = Package.Parent

local Rodux = require(parent.Rodux)

local OverlayFlashActivated = require(Package.Actions.OverlayFlashActivated)
local OverlayFlashDeactivated = require(Package.Actions.OverlayFlashDeactivated)

return Rodux.createReducer(false, {
	[OverlayFlashActivated.name] = function(_: boolean, _): boolean
		return true
	end,

	[OverlayFlashDeactivated.name] = function(_: boolean, _): boolean
		return false
	end,
})