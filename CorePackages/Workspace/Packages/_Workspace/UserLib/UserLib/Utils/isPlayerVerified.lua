local UserLib = script:FindFirstAncestor("UserLib")
local parent = UserLib.Parent

local SharedFlags = require(parent.SharedFlags)

local getFFlagOverridePlayerVerifiedBadge = SharedFlags.getFFlagOverridePlayerVerifiedBadge
local getFStringWhitelistVerifiedUserId = SharedFlags.getFStringWhitelistVerifiedUserId

local function isPlayerVerified(player)
	if getFFlagOverridePlayerVerifiedBadge() then
		return true
	end

	if tostring(player.UserId) == getFStringWhitelistVerifiedUserId() then
		return true
	end

	if player.HasVerifiedBadge ~= nil then
		return player.HasVerifiedBadge
	end

	return false
end

return isPlayerVerified