local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")

local Types = require(ProfilePlatform.Common.Types)
local getDeepValue = require(ProfilePlatform.Utils.getDeepValue)
local Enums = require(ProfilePlatform.Common.Enums)
local FriendStatus = require(ProfilePlatform.Analytics.FriendStatus)

local dict = {}
dict.Friends = FriendStatus.Friends
dict.Self = FriendStatus.Self
dict.RequestSent = FriendStatus.RequestSent
dict.RequestReceived = FriendStatus.RequestReceived
dict.None = FriendStatus.NotFriends
dict.Invalid = FriendStatus.Unknown
dict.Ineligible = FriendStatus.Ineligible
dict._ = FriendStatus.Unknown

local function getViewerRelationshipFromProfileResponse(p)
	return getDeepValue(p, `responseBody.components.{Enums.Components.UserProfileHeader}.viewerRelationship`)
end

local function getContextualInformationFromProfileResponse(p)
	return getDeepValue(p, `responseBody.components.{Enums.Components.UserProfileHeader}.contextualInformation`)
end

local function getTrustedFriendStatusString(p) -- 1 equivalent call inferred from this helper
	if not p then
		return nil
	end
	local trustedFriendStatus = p.trustedFriendStatus
	return trustedFriendStatus or nil
end

local function mapFriendshipStatusToAnalyticsFriendStatus(friendshipStatus: string) -- 1 equivalent call inferred from this helper
	return dict[friendshipStatus]
end

local function mapViewerRelationshipAndContextToAnalyticsFriendStatus(p, p2)
	local friendshipStatus = p and p.friendshipStatus or "Invalid"
	if p2 and p2.context == Enums.ContextualTypes.AccountDeleted and friendshipStatus == "Friends" then
		return FriendStatus.Ineligible
	end
	return mapFriendshipStatusToAnalyticsFriendStatus(friendshipStatus) -- inferred equivalent call
end

local function isViewerTrustedFriendsFromViewerRelationship(p): boolean
	return getTrustedFriendStatusString(p) == "TrustedFriends" -- inferred equivalent call
end

return {
	getViewerRelationshipFromProfileResponse = getViewerRelationshipFromProfileResponse,
	getContextualInformationFromProfileResponse = getContextualInformationFromProfileResponse,
	mapViewerRelationshipAndContextToAnalyticsFriendStatus = mapViewerRelationshipAndContextToAnalyticsFriendStatus,
	isViewerTrustedFriendsFromViewerRelationship = isViewerTrustedFriendsFromViewerRelationship,
}