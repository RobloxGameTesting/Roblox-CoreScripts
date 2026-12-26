local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local useRelationshipSelector = require(script.Parent.useRelationshipSelector)
local LocalTypes = require(UserSearch.Common.LocalTypes)
local GraphQLServer = require(parent.GraphQLServer)

local UIBlox = require(parent.UIBlox)
local Images = UIBlox.App.ImageSet.Images

local SocialCommon = require(parent.SocialCommon)
local useMutualFriendsText = SocialCommon.Hooks.useMutualFriendsText
local ContextualInfoTypes = SocialCommon.Enums.ContextualInfoTypes

local RoduxPresence = require(UserSearch.Rodux.RoduxPresence)
local PresenceType = RoduxPresence.Enums.PresenceType
local FFlagUserSearchPresenceStoreMigration = require(UserSearch.Flags.FFlagUserSearchPresenceStoreMigration)

local presenceType = if FFlagUserSearchPresenceStoreMigration
	then require(parent.DataHydration).Presence.PresenceEnums.PresenceType
	else nil

local FFlagUserSearchUsePreviousUsernameMatch = require(parent.SharedFlags).FFlagUserSearchUsePreviousUsernameMatch
local FFlagUserSearchUseThisIsYou = require(parent.SharedFlags).FFlagUserSearchUseThisIsYou
local FFlagUserSearchClassmatesInsight = require(parent.SharedFlags).FFlagUserSearchClassmatesInsight

local iconsstatusplayerfriend = Images["icons/status/player/friend"]
local iconsstatusplayerfollowing = Images["icons/status/player/following"]

local function fn(previousUsernames, searchKeyword: string)
	if not previousUsernames or #previousUsernames == 0 then
		return false
	end
	for i = 1, #previousUsernames do
		if string.lower(previousUsernames[i]) == string.lower(searchKeyword) then
			return previousUsernames[i]
		end
	end
	return false
end

local function useContextualInfo(data)
	local relationshipSelector = useRelationshipSelector(data.userId)

	local shouldUseCompactTiles = data.shouldUseCompactTiles
	local shouldUseCompactTiles2 = data.shouldUseCompactTiles

	local localization = useLocalization({
		youAreFriends = if shouldUseCompactTiles then nil else "Feature.PlayerSearchResults.Label.YouAreFriends",
		youAreFollowing = if shouldUseCompactTiles then nil else "Feature.PlayerSearchResults.Label.YouAreFollowing",
		thisIsYou = if FFlagUserSearchUseThisIsYou then "Feature.PlayerSearchResults.Label.ThisIsYou"
			elseif shouldUseCompactTiles then nil
			else "Feature.PlayerSearchResults.Label.ThisIsYou",

		friend = shouldUseCompactTiles and "Feature.Friends.Label.Friend" or nil,
		following = shouldUseCompactTiles and "Feature.Friends.Label.Following" or nil,
		you = shouldUseCompactTiles and "Feature.PlayerSearchResults.Label.You" or nil,
		newUsername = "Feature.PlayerSearchResults.Label.NewUsername",
		frequents = "Feature.Friends.Label.Frequent",
		classmates = FFlagUserSearchClassmatesInsight and "Feature.Schools.Label.Classmates" or nil,
	})

	local profileInsight = data.profileInsight
	local len = profileInsight and profileInsight.mutualFriends and #profileInsight.mutualFriends or 0
	local text = useMutualFriendsText(len)

	if relationshipSelector.isMyself then
		return {
			text = if FFlagUserSearchUseThisIsYou then localization.thisIsYou
				elseif shouldUseCompactTiles then localization.you
				else localization.thisIsYou,
		}, ContextualInfoTypes.IsMyself
	end

	local v
	if FFlagUserSearchUsePreviousUsernameMatch then
		v = data.isPreviousUsernameMatch
	else
		v = fn(data.previousUsernames, data.searchKeyword)
	end
	if v then
		return { text = localization.newUsername }, ContextualInfoTypes.PreviousUsername
	end

	local v2, v3

	if relationshipSelector.status == Enum.FriendStatus.Friend then
		if data.shouldUseCompactTiles then
			local v4
			if FFlagUserSearchPresenceStoreMigration then
				v4 = data.userPresence and data.userPresence.userPresenceType == presenceType.InGame
			else
				v4 = data.userPresence and data.userPresence.userPresenceType == PresenceType.InGame
			end
			if v4 and data.userPresence and data.userPresence.lastLocation and data.userPresence.universeId then
				return { text = data.userPresence.lastLocation }, ContextualInfoTypes.ExperienceLastLocation
			end
		end
		v2 = {
			text = if shouldUseCompactTiles then localization.friend else localization.youAreFriends,
			icon = if shouldUseCompactTiles2 then nil else iconsstatusplayerfriend,
		}
		v3 = ContextualInfoTypes.Friend
	elseif relationshipSelector.following == true then
		v2 = {
			text = if shouldUseCompactTiles then localization.following else localization.youAreFollowing,
			icon = if shouldUseCompactTiles2 then nil else iconsstatusplayerfollowing,
		}
		v3 = ContextualInfoTypes.Following
	else
		if profileInsight then
			if len > 0 then
				v2 = {
					text = text,
					icon = if shouldUseCompactTiles2 then nil else iconsstatusplayerfriend,
				}
				v3 = ContextualInfoTypes.MutualFriends
				return v2, v3
			elseif profileInsight.isOfflineFrequents then
				return { text = localization.frequents }, ContextualInfoTypes.Frequents
			end
		end

		if FFlagUserSearchClassmatesInsight and profileInsight and profileInsight.isClassmate then
			return { text = localization.classmates }, ContextualInfoTypes.Classmates
		end

		v2 = nil
		v3 = nil
	end

	return v2, v3
end

return useContextualInfo