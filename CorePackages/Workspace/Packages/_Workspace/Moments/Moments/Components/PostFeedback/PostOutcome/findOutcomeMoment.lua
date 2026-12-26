local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsTypes = require(parent.MomentsTypes)

local fetchMomentsByIds = require(Moments.Stores.GetMomentsStore.fetchMomentsByIds)
local shouldShowMomentInFeed = require(Moments.Stores.GetMomentsStore.shouldShowMomentInFeed)

local ShareLinkTargetIdType = MomentsTypes.Enums.ShareLinkTargetIdType

local function fetchOnce(text: string, creatorId: number)
	local success, result = pcall(function()
		return fetchMomentsByIds({ text }, ShareLinkTargetIdType.FeedItemId):expect()
	end)
	if not success or type(result) ~= "table" or type(result.moments) ~= "table" then
		return nil
	end
	local text2 = string.lower(text)
	for _, moment in result.moments do
		local recommendationMetadata = moment.recommendationMetadata
		if
			recommendationMetadata ~= nil
			and type(recommendationMetadata.feedItemId) == "string"
			and string.lower(recommendationMetadata.feedItemId) == text2
			and moment.creatorId == creatorId
			and shouldShowMomentInFeed(moment)
		then
			return moment
		end
	end
	return nil
end

local function findOutcomeMoment(text: string, creatorId: number)
	for i = 1, 3 do
		if i > 1 then
			task.wait(2)
		end
		local once = fetchOnce(text, creatorId)
		if once ~= nil then
			return once
		end
	end
	return nil
end

return findOutcomeMoment