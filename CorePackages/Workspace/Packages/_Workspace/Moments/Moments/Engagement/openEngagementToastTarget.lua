local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local MomentsTypes = require(parent.MomentsTypes)
local RobloxAppEvents = require(parent.RobloxAppEvents)

local GetDeepLinkStore = require(Moments.Stores.GetDeepLinkStore)

local ShareLinkTargetIdType = MomentsTypes.Enums.ShareLinkTargetIdType

local function openEngagementToastTarget(data)
	local hasCommentId = (
		data.kind == "comments"
		or data.kind == "likes"
		or data.kind == "rollup" and data.category == "commenter"
	)
		and data.commentId ~= nil
	GetDeepLinkStore().setDeepLinkedMoment(
		data.feedItemId,
		ShareLinkTargetIdType.FeedItemId,
		if hasCommentId then { commentId = data.commentId } else nil
	)
	RobloxAppEvents.ReloadPage:fire(AppPage.Moments)
end

return openEngagementToastTarget