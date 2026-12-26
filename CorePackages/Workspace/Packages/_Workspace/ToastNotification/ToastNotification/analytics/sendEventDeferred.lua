local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local parent = script.Parent.Parent
local parent2 = parent.Parent
local getPlatformTarget = require(parent2.Analytics).getPlatformTarget
local Cryo = require(parent2.Cryo)

return function(object)
	local playSessionId = RbxAnalyticsService:GetPlaySessionId()

	return function(p: string, p2: string, options)
		local joined = Cryo.Dictionary.join(options or {}, { playSessionId = playSessionId })

		object:SendEventDeferred(getPlatformTarget(), p, p2, joined)
	end
end