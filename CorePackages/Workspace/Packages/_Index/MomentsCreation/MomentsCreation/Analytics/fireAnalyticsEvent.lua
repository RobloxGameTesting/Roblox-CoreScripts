local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local MomentsCommon = require(parent.MomentsCommon)

local hostAnalyticsListener = require(MomentsCreation.Analytics.hostAnalyticsListener)

local fireAnalyticsEvent = MomentsCommon.Analytics.fireAnalyticsEvent

local function fireAnalyticsEvent2(a, b)
	fireAnalyticsEvent(a, b)

	local hostAnalyticsListenerValue = hostAnalyticsListener.get()
	if hostAnalyticsListenerValue ~= nil then
		hostAnalyticsListenerValue(a, b)
	end
end

return fireAnalyticsEvent2