local Package = script.Parent.Parent
local parent = Package.Parent

local Rodux = require(parent.Rodux)
local Cryo = require(parent.Cryo)
local Types = require(Package.Types)

local CapturesRetrieved = require(Package.Actions.CapturesRetrieved)
local CaptureManagerClosed = require(Package.Actions.CaptureManagerClosed)
local CaptureManagerOpened = require(Package.Actions.CaptureManagerOpened)
local UpdateSelectedCaptures = require(Package.Actions.UpdateSelectedCaptures)

local v = {
	IsOpen = false,
	SelectedCaptures = {},
}

return Rodux.createReducer(v, {
	[CaptureManagerClosed.name] = function(p, _)
		return Cryo.Dictionary.join(p, {
			IsOpen = false,
			SelectedCaptures = {},
		})
	end,

	[CaptureManagerOpened.name] = function(p, _)
		return Cryo.Dictionary.join(p, { IsOpen = true })
	end,

	[CapturesRetrieved.name] = function(p, p2)
		return Cryo.Dictionary.join(p, {
			IsOpen = p.IsOpen and #p2.captures > 0,
			SelectedCaptures = {},
		})
	end,

	[UpdateSelectedCaptures.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { SelectedCaptures = p2.selectedCaptures })
	end,
})