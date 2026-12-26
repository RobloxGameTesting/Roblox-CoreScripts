local Package = script.Parent.Parent
local parent = Package.Parent

local Rodux = require(parent.Rodux)

local MenuClosed = require(Package.Actions.MenuClosed)
local MenuOpened = require(Package.Actions.MenuOpened)

return Rodux.createReducer(false, {
	[MenuClosed.name] = function(_: boolean, _): boolean
		return false
	end,

	[MenuOpened.name] = function(_: boolean, _): boolean
		return true
	end,
})