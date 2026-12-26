local parent = script.Parent
local parent2 = parent.Parent
local networkRequests = parent.networkRequests

local FFlagContentFeedEnableReactions = require(parent2.SharedFlags).FFlagContentFeedEnableReactions

local createAddReaction = require(networkRequests.createAddReaction)
local createCheckMomentsEligibility = require(networkRequests.createCheckMomentsEligibility)
local createDeletePost = require(networkRequests.createDeletePost)
local createGetPostsByCursor = require(networkRequests.createGetPostsByCursor)
local createGetPostsByPostId = require(networkRequests.createGetPostsByPostId)
local createGetPostsByUserId = require(networkRequests.createGetPostsByUserId)
local createGetThumbnailByAssetId = require(networkRequests.createGetThumbnailByAssetId)
local createRemoveReaction = require(networkRequests.createRemoveReaction)

return function(p)
	return {
		AddReaction = if FFlagContentFeedEnableReactions then createAddReaction(p) else nil,
		CheckMomentsEligibility = createCheckMomentsEligibility(p),
		DeletePost = createDeletePost(p),
		GetActiveCategories = require(networkRequests.createGetActiveCategories)(p),
		GetPostsByCursor = createGetPostsByCursor(p),
		GetPostsByPostId = createGetPostsByPostId(p),
		GetPostsByUserId = createGetPostsByUserId(p),
		GetThumbnailByAssetId = createGetThumbnailByAssetId(p),
		RemoveReaction = if FFlagContentFeedEnableReactions then createRemoveReaction(p) else nil,
	}
end