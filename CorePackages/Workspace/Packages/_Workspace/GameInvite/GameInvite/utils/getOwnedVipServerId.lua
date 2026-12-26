local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local Promise = require(parent.Promise)

local promise

local function fetchOwnedVipServerId()
	local vipServerNumericId = game:GetVipServerNumericId()
	if vipServerNumericId <= 0 then
		return nil
	end

	local getIsVipServerOwner = game:GetService("RobloxReplicatedStorage")
		:WaitForChild("GetIsVipServerOwner", 2)
	return if getIsVipServerOwner:InvokeServer() then vipServerNumericId else nil
end

local function getOwnedVipServerId()
	if promise == nil then
		promise = Promise.try(fetchOwnedVipServerId)
	end
	return promise
end

return getOwnedVipServerId