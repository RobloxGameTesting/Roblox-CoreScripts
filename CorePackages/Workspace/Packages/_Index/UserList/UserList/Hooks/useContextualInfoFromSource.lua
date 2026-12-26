local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local Localization = require(parent.Localization)
local SocialCommon = require(parent.SocialCommon)
local Enums = require(UserList.Common.Enums)
local Types = require(UserList.Common.Types)
local TextKeys = require(UserList.Common.TextKeys)
local escapeRichText = require(UserList.Common.escapeRichText)

local useLocalization = Localization.Hooks.useLocalization
local getMutualFriendsText = SocialCommon.Utils.getMutualFriendsText
local ContextInfoTypes = Enums.ContextInfoTypes

local function isEmpty(name: string?): boolean -- 2 equivalent calls inferred from this helper
	return name == nil or name == ""
end

local functions = {
	[ContextInfoTypes.MutualFriends] = function(p)
		return { TextKeys.MutualFriends, numConnections = p.mutualFriendsCount or 0 }
	end,
	[ContextInfoTypes.HaveContact] = function(p)
		if isEmpty(p.contactName) then -- inferred equivalent call
			return nil
		end
		return { TextKeys.FromContactName, contactName = escapeRichText(p.contactName) }
	end,
	[ContextInfoTypes.FromCI] = function()
		return TextKeys.FoundFromContactImporter
	end,
	[ContextInfoTypes.FromQR] = function()
		return TextKeys.FoundThroughQRCode
	end,
	[ContextInfoTypes.FromExperience] = function(p)
		if isEmpty(p.sentFromExperienceName) then -- inferred equivalent call
			return nil
		end
		return { TextKeys.SentFromExperience, gameName = escapeRichText(p.sentFromExperienceName) }
	end,
	[ContextInfoTypes.OffNetworkFriendRequest] = function()
		return TextKeys.ConnectionRequest
	end,
	[ContextInfoTypes.NewFriend] = function()
		return TextKeys.NewFriend
	end,
	[ContextInfoTypes.SchoolMemberList] = function()
		return TextKeys.Classmates
	end,
	[ContextInfoTypes.FollowingUser] = function()
		return TextKeys.YouAreFollowing
	end,
	[ContextInfoTypes.FollowingMe] = function()
		return TextKeys.FollowsYou
	end,
}

local function useContextualInfoFromSource(p)
	local kind = if p then p.type else nil
	local fn = if kind then functions[kind] else nil
	local isMutualFriends = kind == ContextInfoTypes.MutualFriends
	local mutualFriendsCount = p and p.mutualFriendsCount or 0
	local localization = useLocalization({
		text = if p and fn then fn(p) else nil,
		singularMutualFriend = if isMutualFriends then TextKeys.MutualFriend else nil,
	})

	local text = if isMutualFriends
		then getMutualFriendsText({
			mutualFriendsCount = mutualFriendsCount,
			localized = {
				mutualConnections = localization.text,
				singularMutualConnection = localization.singularMutualFriend,
			},
		})
		else localization.text

	return React.useMemo(function()
		return if text == nil or text == "" then nil else { text = text }
	end, { text })
end

return useContextualInfoFromSource