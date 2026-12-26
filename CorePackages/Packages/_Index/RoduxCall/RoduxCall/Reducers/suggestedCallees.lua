local RoduxCall = script:FindFirstAncestor("RoduxCall")
local parent = RoduxCall.Parent
local Rodux = require(parent.Rodux)
local SuggestedCalleeModel = require(RoduxCall.Models).SuggestedCalleeModel
local ClearSuggestedCallees = require(RoduxCall.Actions).ClearSuggestedCallees

local roduxCallTypes = require(script.Parent.Parent.roduxCallTypes)

local v = { suggestedCallees = {} }

return function(p)
	local networkingCall = p.NetworkingCall
	return Rodux.createReducer(v, {
		[networkingCall.GetSuggestedCallees.Succeeded.name] = function(_, p)
			local suggestedCallees = p.responseBody.suggestedCallees

			local suggestedCallees2 = {}
			for _, suggestedCallee in ipairs(suggestedCallees) do
				assert(SuggestedCalleeModel.isValid(suggestedCallee))
				local formatted = SuggestedCalleeModel.format(suggestedCallee)
				suggestedCallees2[#suggestedCallees2 + 1] = formatted
			end

			return { suggestedCallees = suggestedCallees2 }
		end,
		[ClearSuggestedCallees.name] = function(_, _)
			return v
		end,
	})
end