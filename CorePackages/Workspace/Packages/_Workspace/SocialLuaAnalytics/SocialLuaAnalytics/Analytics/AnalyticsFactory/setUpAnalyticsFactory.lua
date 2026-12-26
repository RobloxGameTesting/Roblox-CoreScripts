local SocialLuaAnalytics = script:FindFirstAncestor("SocialLuaAnalytics")
local parent = SocialLuaAnalytics.Parent

local Cryo = require(parent.Cryo)

local AnalyticsFactory = require(script.Parent.AnalyticsFactory)

local Types = require(script.Parent.Parent.Types)

local function setUpAnalyticsFactory(upAnalyticsFactory)
	return function(p)
		local joined = Cryo.Dictionary.join(
			upAnalyticsFactory.staticInfoForAllEvents or {},
			p and p.infoForAllEvents or {}
		)

		return AnalyticsFactory(Cryo.Dictionary.join(upAnalyticsFactory, {
			infoForAllEvents = joined,
		}))
	end
end

return setUpAnalyticsFactory