local parent = script.Parent.Parent.Parent.Parent
local types = parent.Types
local ReducerTypes = require(types.ReducerTypes)
local parent2 = parent.Parent
local ActionTypes = require(types.ActionTypes)
local Dash = require(parent2.Dash)

return function(p)
	local userContactIds = p.responseBody.userContactIds
	local dict = {}

	Dash.forEach(userContactIds, function(userContactId)
		dict[userContactId] = {}
	end)

	return dict
end