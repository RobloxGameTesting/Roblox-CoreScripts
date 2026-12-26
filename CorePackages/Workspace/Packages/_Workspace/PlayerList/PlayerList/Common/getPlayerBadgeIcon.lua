local parent = script.Parent.Parent
local parent2 = parent.Parent

local builderIcon = require(parent.Common.builderIcon)
local SharedFlags = require(parent2.SharedFlags)
local FFlagEnableBlackbirdCheck = SharedFlags.FFlagEnableBlackbirdCheck
local FFlagHidePremiumIconography = SharedFlags.FFlagHidePremiumIconography

local byFriendStatus = {
	[Enum.FriendStatus.Friend] = builderIcon("two-people", "Filled"),
	[Enum.FriendStatus.FriendRequestReceived] = builderIcon("person-clock", "Filled"),
}
local result = builderIcon("circle-slash")
local result2 = builderIcon("hammer-code", "Filled")
local result3 = builderIcon("person-check", "Filled")
local result4 = builderIcon("premium")

local function getSocialIcon(p) -- 1 equivalent call inferred from this helper
	if not p then
		return nil
	end
	if p.isBlocked then
		return result
	end
	return byFriendStatus[p.friendStatus]
end

local function getPlayerBadgeIcon(player, player2, p, p2)
	if not player then
		return nil
	end
	local socialIcon = getSocialIcon(p2) -- inferred equivalent call
	if socialIcon then
		return socialIcon
	elseif p and p.isPlaceOwner then
		return result2
	elseif player.CustomPlayerIcons and player.CustomPlayerIcons[player2.UserId] then
		return player.CustomPlayerIcons[player2.UserId]
	elseif p and p.specialGroupIcon then
		return p.specialGroupIcon
	elseif p2 and p2.isFollowing then
		return result3
	end

	local isPremium = player2.MembershipType == Enum.MembershipType.Premium
	if FFlagEnableBlackbirdCheck then
		if game:GetEngineFeature("ReadHasRobloxSubscriptionLua") and player2.HasRobloxSubscription then
			return player.SubscriptionIcon
		end
		if not FFlagHidePremiumIconography and isPremium then
			return result4
		end
	elseif isPremium then
		return result4
	end

	return nil
end

return getPlayerBadgeIcon