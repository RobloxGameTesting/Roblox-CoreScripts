local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local Cryo = require(parent.Cryo)

local useLocalization = require(parent.Localization).Hooks.useLocalization
local TextKeys = require(ProfilePlatform.Common.TextKeys)

local UIBlox = require(parent.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local PlayerContext = UIBlox.App.Indicator.PlayerContext

local UserProfiles = require(parent.UserProfiles)

local function truncateSomeNames(text: string, p): string
	if p.shouldTruncateLongNames and #text >= 13 then
		return string.format("%s%s", string.sub(text, 1, 12), "…")
	end
	return text
end

local function getNamesListText(list, p): string
	local list2 = {}
	for i = 1, math.min(#list, 3) do
		table.insert(list2, list[i])
	end

	return table.concat(
		Cryo.List.map(list2, function(text)
			return truncateSomeNames(text, p)
		end),
		", "
	)
end

local function getOthersText(mutualFriendsCount: number, len: number, localization) -- 1 equivalent call inferred from this helper
	local oneMutualFriendText = localization.oneMutualFriendText
	local pluralMutualFriendsText = localization.pluralMutualFriendsText
	local oneOtherMutualFriendText = localization.oneOtherMutualFriendText
	local pluralOtherMutualFriendsText = localization.pluralOtherMutualFriendsText

	if mutualFriendsCount == 1 then
		return oneMutualFriendText
	elseif mutualFriendsCount <= 3 then
		return pluralMutualFriendsText
	end

	local difference = mutualFriendsCount - len
	local text = if difference == 1 then oneOtherMutualFriendText else pluralOtherMutualFriendsText

	return `+ {difference} {text}`
end

local function getText(mutualFriendsCount: number, combinedNames, p, localization): string -- 1 equivalent call inferred from this helper
	local namesListText = getNamesListText(combinedNames, p)
	local len = math.min(#combinedNames, 3)
	local othersText = getOthersText(mutualFriendsCount, len, localization) -- inferred equivalent call

	return `{namesListText} {othersText}`
end

local function contextualPresence(p)
	local localization = useLocalization({
		oneMutualFriendText = TextKeys.OneMutualFriend,
		pluralMutualFriendsText = TextKeys.PluralMutualFriends,
		oneOtherMutualFriendText = TextKeys.OneOtherMutualFriend,
		pluralOtherMutualFriendsText = TextKeys.PluralOtherMutualFriends,
	})

	local mutualFriendsCount = p.mutualFriendsCount

	local mapped = Cryo.List.map(p.mutualFriends, function(mutualFriend)
		return tostring(mutualFriend)
	end)

	local userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
		userIds = mapped,
		query = UserProfiles.Queries.userProfilesCombinedNameByUserIds,
	})

	local combinedNames = {}
	local text = ""
	local len = #p.mutualFriends

	if userProfilesFetch.data then
		for i, v in ipairs(mapped) do
			local combinedName = UserProfiles.Selectors.getCombinedNameFromId(userProfilesFetch.data, v)
			text ..= combinedName
			if i ~= len then
				text ..= ", "
			end
			combinedNames[i] = combinedName
		end
	end
	local text2 = getText(mutualFriendsCount, combinedNames, { -- inferred equivalent call
		shouldTruncateLongNames = mutualFriendsCount > 1,
	}, localization)
	return React.createElement(PlayerContext, {
		icon = Images["icons/status/player/friend"],
		text = text2,
		textHeight = 30,
	})
end

return contextualPresence