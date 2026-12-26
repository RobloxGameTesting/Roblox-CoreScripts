local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)

local function getDigestVariant(data): string? -- 1 equivalent call inferred from this helper
	if data.kind ~= "rollup" then
		return nil
	elseif data.category == "commenter" then
		return "commenterLikedComments"
	elseif data.category ~= "creator" then
		return nil
	end
	return (data.counts.moments or 1) <= 1 and "creatorMoment" or "creatorMoments"
end

local function makeEngagementToastEventFields(data, trigger)
	local commenters = data.counts.commenters or #data.actorUserIds
	local digestVariant = getDigestVariant(data) -- inferred equivalent call
	return {
		kind = data.kind,

		feedItemId = if data.feedItemId ~= "" then data.feedItemId else nil,
		commentId = data.commentId,
		actorCount = tostring(commenters),
		trigger = if trigger ~= nil then trigger else nil,
		digestVariant = if digestVariant ~= nil then digestVariant else nil,
	}
end

return makeEngagementToastEventFields