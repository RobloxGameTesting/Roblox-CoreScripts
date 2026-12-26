local RoduxCall = script:FindFirstAncestor("RoduxCall")
local parent = RoduxCall.Parent
local Rodux = require(parent.Rodux)
local CallStateModel = require(RoduxCall.Models).CallStateModel
local UpdateCall = require(RoduxCall.Actions).UpdateCall

local roduxCallTypes = require(script.Parent.Parent.roduxCallTypes)

return function()
	return Rodux.createReducer(nil, {
		[UpdateCall.name] = function(_, p)
			local call = p.payload.call
			return CallStateModel.format(call)
		end,
	})
end