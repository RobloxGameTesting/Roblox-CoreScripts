local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)

local function makeFeedActionFields(momentId: string, feedItemId: string?, feedSessionId: string?, action: string?)
	if feedItemId == nil or feedItemId == "" then
		local text = feedItemId == nil and "nil" or "empty"
		MomentsCommon.Analytics.reportMomentSkip("feed_action", text, { action = action })
		return nil
	end
	return {
		momentId = momentId,
		feedItemId = feedItemId,
		feedSessionId = feedSessionId or "",
	}
end

return makeFeedActionFields