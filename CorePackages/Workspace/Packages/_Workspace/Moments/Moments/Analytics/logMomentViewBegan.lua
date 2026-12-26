local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)

local makeMomentViewBeganFields = require(script.Parent.makeMomentViewBeganFields)

local Analytics = MomentsCommon.Analytics
local EventNames = Analytics.EventNames

local function logMomentViewBegan(input, p: string, p2: string?, flag: boolean?)
	Analytics.reportMomentsViewBegan(p)

	local momentViewBeganFields = makeMomentViewBeganFields(input, p, p2, flag)
	if momentViewBeganFields ~= nil then
		Analytics.fireAnalyticsEvent(EventNames.MomentViewBegan, momentViewBeganFields)
	end
end

return logMomentViewBegan