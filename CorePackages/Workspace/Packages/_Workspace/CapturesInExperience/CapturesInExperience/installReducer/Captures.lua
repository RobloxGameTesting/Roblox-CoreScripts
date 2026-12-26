local Package = script.Parent.Parent
local parent = Package.Parent

local Rodux = require(parent.Rodux)

local CapturesRetrieved = require(Package.Actions.CapturesRetrieved)
local Types = require(Package.Types)

local v = {}

return Rodux.createReducer(v, {
	[CapturesRetrieved.name] = function(_, p)
		return p.captures
	end,
})