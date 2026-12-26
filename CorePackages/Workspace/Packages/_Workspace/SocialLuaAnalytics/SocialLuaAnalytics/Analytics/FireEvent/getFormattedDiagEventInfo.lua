local SocialLuaAnalytics = script:FindFirstAncestor("SocialLuaAnalytics")

local DiagEventTypes = require(SocialLuaAnalytics.Analytics.Enums).DiagEventTypes

local Types = require(script.Parent.Parent.Types)

local function formatValue(callback, p) -- 3 equivalent calls inferred from this helper
	return if type(callback) == "function" then callback(p) else callback
end

local function getFormattedDiagEventInfo()
	return function(data, p)
		local name = formatValue(data.name, p) -- inferred equivalent call
		local kind = data.type or DiagEventTypes.Counter
		local formattedValue
		if kind == DiagEventTypes.Stats then
			formattedValue = formatValue(data.stats, p) or 0 -- inferred equivalent call
		else
			formattedValue = formatValue(data.count, p) or 1 -- inferred equivalent call
		end
		local platformSpecificity = data.platformSpecificity

		return {
			type = kind,
			name = name,
			value = formattedValue,
			platformSpecificity = platformSpecificity,
		}
	end
end

return getFormattedDiagEventInfo