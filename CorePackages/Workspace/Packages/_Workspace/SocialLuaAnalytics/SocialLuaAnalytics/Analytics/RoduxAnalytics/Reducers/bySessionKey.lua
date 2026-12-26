local parent = script.Parent.Parent.Parent.Parent
local dependencies = require(parent.dependencies)
local Rodux = dependencies.Rodux
local Dash = dependencies.Dash

local Package = script.Parent.Parent
local AnalyticsTypes = require(Package.AnalyticsTypes)
local SessionIdUpdated = require(Package.Actions.SessionIdUpdated)

local v = {}

return function(_)
	return Rodux.createReducer(v, {
		[SessionIdUpdated.name] = function(p, p2)
			local sessionKey = p2.payload.sessionKey
			local sessionId = p2.payload.sessionId

			return Dash.join(p or v, { [sessionKey] = sessionId })
		end,
	})
end