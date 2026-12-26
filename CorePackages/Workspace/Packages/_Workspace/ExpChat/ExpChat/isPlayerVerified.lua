local ExpChat = script:FindFirstAncestor("ExpChat")

local getFFlagOverridePlayerVerifiedBadge = require(ExpChat.Flags.getFFlagOverridePlayerVerifiedBadge)
local getFStringWhitelistVerifiedUserId = require(ExpChat.Flags.getFStringWhitelistVerifiedUserId)

local function isPlayerVerified(player)
	if getFFlagOverridePlayerVerifiedBadge() then
		return true
	end

	if tostring(player.UserId) == getFStringWhitelistVerifiedUserId() then
		return true
	end

	return player.HasVerifiedBadge
end

return isPlayerVerified