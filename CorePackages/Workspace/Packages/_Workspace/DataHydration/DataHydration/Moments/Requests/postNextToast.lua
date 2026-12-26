local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local MomentsTypes = require(parent.MomentsTypes)
local MomentsStoreTypes = require(DataHydration.Moments.MomentsStoreTypes)
local constructApiUrl = require(DataHydration.Moments.Util.constructApiUrl)

local kindSet = {
	comments = true,
	reactionMilestone = true,
	likes = true,
	rollup = true,
}

local categorySet = {
	creator = true,
	commenter = true,
}

local function optionalNumber(value) -- 7 equivalent calls inferred from this helper
	return if type(value) == "number" then value else nil
end

local function asObject(p) -- 2 equivalent calls inferred from this helper
	return if type(p) == "table" then p else {}
end

local function decodeToast(toast)
	assert(type(toast) == "table", "postNextToast: toast was not an object")

	local kind = toast.kind
	assert(type(kind) == "string" and kindSet[kind], `postNextToast: unknown toast kind {tostring(kind)}`)
	local feedItemId = toast.feedItemId
	assert(type(feedItemId) == "string", "postNextToast: toast had no feedItemId")

	local actorUserIds = {}
	local toastActorUserIds = toast.actorUserIds
	if type(toastActorUserIds) == "table" then
		for _, actorUserId in toastActorUserIds do
			if type(actorUserId) == "number" then
				table.insert(actorUserIds, actorUserId)
			end
		end
	end

	local category = toast.category
	local category2 = if type(category) == "string" and categorySet[category] then category else nil

	local object = asObject(toast.counts) -- inferred equivalent call
	local counts = {
		comments = optionalNumber(object.comments), -- inferred equivalent call
		commenters = optionalNumber(object.commenters), -- inferred equivalent call
		milestone = optionalNumber(object.milestone), -- inferred equivalent call
		moments = optionalNumber(object.moments), -- inferred equivalent call
		reactionMilestones = optionalNumber(object.reactionMilestones), -- inferred equivalent call
		likedComments = optionalNumber(object.likedComments), -- inferred equivalent call
	}
	local commentId = toast.commentId

	return {
		kind = kind,
		category = category2,
		feedItemId = feedItemId,
		commentId = if type(commentId) == "string" then commentId else nil,
		actorUserIds = actorUserIds,
		counts = counts,
		truncated = toast.truncated == true,
	}
end

local function postNextToast(body, network)
	local url, headers = constructApiUrl("engagement-activity-api/v1/activity/next-toast")

	return HttpClient.fetch({
		method = "POST",
		url = url,
		headers = headers,
		body = body,
		analyticsKey = "moments.next-toast",
		network = network,
		retry = false,

		decode = function(text)
			local object = asObject(text) -- inferred equivalent call
			return {
				toast = if object.toast ~= nil then decodeToast(object.toast) else nil,
				retryAfter = optionalNumber(object.retryAfter), -- inferred equivalent call
			}
		end,
	})
end

return postNextToast