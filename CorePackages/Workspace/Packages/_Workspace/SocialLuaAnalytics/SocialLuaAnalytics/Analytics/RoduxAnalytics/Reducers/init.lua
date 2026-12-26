local parent = script.Parent.Parent.Parent
local dependencies = require(parent.dependencies)
local Rodux = dependencies.Rodux
local AnalyticsTypes = require(script.Parent.AnalyticsTypes)

local bySessionKey = require(script.bySessionKey)

return function(p)
	return Rodux.combineReducers({ bySessionKey = bySessionKey(p) })
end