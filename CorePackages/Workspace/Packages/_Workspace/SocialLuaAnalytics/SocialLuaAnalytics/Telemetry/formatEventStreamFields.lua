local HttpService = game:GetService("HttpService")
local SocialLuaAnalytics = script:FindFirstAncestor("SocialLuaAnalytics")
local parent = SocialLuaAnalytics.Parent
local Cryo = require(parent.Cryo)

local function formatEventStreamFields(p)
	return Cryo.Dictionary.map(p, function(value, index)
		if type(value) == "table" then
			local success, result = pcall(function()
				return HttpService:JSONEncode(value)
			end)
			if success then
				return result, index
			end

			return "", index
		end
		return tostring(value), index
	end)
end

return formatEventStreamFields