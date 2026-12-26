local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local tutils = require(parent.tutils)
local Players = game:GetService("Players")
local UserLib = require(parent.UserLib)

local function selectPlayer(p)
	return {
		playerName = p.playerName,
		playerId = p.playerId,
	}
end

local function useInspectPlayer()
	local result = useSelector(selectPlayer, tutils.deepEqual)
	local playerName = if result then result.playerName else nil
	local playerId = if result then tonumber(result.playerId) else nil
	local player = playerId and Players:GetPlayerByUserId(playerId)
	local playerVerified = if player then UserLib.Utils.isPlayerVerified(player) else false

	return {
		playerName = playerName,
		playerId = playerId,
		hasVerifiedBadge = playerVerified,
	}
end

return useInspectPlayer