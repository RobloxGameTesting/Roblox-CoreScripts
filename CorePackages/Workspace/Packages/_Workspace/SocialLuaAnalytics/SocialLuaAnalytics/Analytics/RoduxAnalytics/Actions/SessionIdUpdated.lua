local parent = script.Parent.Parent.Parent.Parent
local dependencies = require(parent.dependencies)
local AnalyticsTypes = require(script.Parent.Parent.AnalyticsTypes)

local Rodux = dependencies.Rodux

return Rodux.makeActionCreator(script.Name, function(payload)
	return { payload = payload }
end)