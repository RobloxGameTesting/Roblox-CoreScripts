local SocialLuaAnalytics = script:FindFirstAncestor("SocialLuaAnalytics")

local DiagEventTypes = require(SocialLuaAnalytics.Analytics.Enums).DiagEventTypes
local getPlatformSuffix = require(script.Parent.getPlatformSuffix)

local Types = require(script.Parent.Parent.Types)

return function(object)
	return function(data)
		local text = `{data.name}{getPlatformSuffix(data.platformSpecificity)}`

		if data.type == DiagEventTypes.Stats then
			object:reportStats(text, data.value)
		else
			object:reportCounter(text, data.value)
		end

		return data
	end
end