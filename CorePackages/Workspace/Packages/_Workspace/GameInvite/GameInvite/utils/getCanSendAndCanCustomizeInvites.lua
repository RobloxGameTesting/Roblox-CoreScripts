local GameInvite = script:FindFirstAncestor("GameInvite")

local GameInviteDependencies = require(GameInvite.GameInviteDependencies)
local networkImpl = GameInviteDependencies.networkImpl
local gameInviteModalType = require(GameInvite.gameInviteModalType)

local GetCanSendAndCanCustomizeInvites = require(GameInvite.Requests.GetCanSendAndCanCustomizeInvites)

return function(p, p2: number?)
	local success, result = GetCanSendAndCanCustomizeInvites(networkImpl, p, p2):await()

	if success and result and result.responseBody then
		return result.responseBody.canPrompt or false, result.responseBody.canCustomize or false
	end

	return true, false
end