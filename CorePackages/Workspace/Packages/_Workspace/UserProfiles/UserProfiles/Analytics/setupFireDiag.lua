local parent = script.Parent.Parent
local parent2 = parent.Parent

local SocialLuaAnalytics = require(parent2.SocialLuaAnalytics)
local fireDiagCounter = SocialLuaAnalytics.Analytics.FireEvent.fireDiagCounter
local fireDiag = SocialLuaAnalytics.Analytics.FireEvent.fireDiag

local FFlagUserProfilesLogErrorCodes = require(parent.Flags.FFlagUserProfilesLogErrorCodes)

local DiagCountersList = require(script.Parent.DiagCountersList)
local EventNames = require(script.Parent.EventNames)

return function(p)
	if FFlagUserProfilesLogErrorCodes then
		local fn = fireDiag({
			diagImpl = p.analytics.Diag,
			eventList = DiagCountersList,
		})

		return function(key, p)
			if DiagCountersList[key] then
				return fn(key, p)
			end

			return key
		end
	end
	local fn = fireDiagCounter({
		diagImpl = p.analytics.Diag,
		eventList = DiagCountersList,
	})

	return function(key)
		if DiagCountersList[key] then
			return fn(key)
		end

		return key
	end
end