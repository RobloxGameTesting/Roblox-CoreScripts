local parent = script.Parent.Parent
local dependencies = require(parent.dependencies)

local Rodux = dependencies.Rodux
local RoduxNetworking = dependencies.RoduxNetworking
local RoduxAliases = dependencies.RoduxAliases

return function()
	return Rodux.combineReducers({
		Aliases = RoduxAliases.installReducer(),
		NetworkStatus = RoduxNetworking.installReducer(),
	})
end