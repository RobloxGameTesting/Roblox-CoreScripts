local GameInvite = script:FindFirstAncestor("GameInvite")

local ServerType = require(GameInvite.Enums.ServerType)

local function canShareGameInviteLink(p: number, p2, flag: boolean?)
	return p > 0 and p2.isCoreScript and p2.serverType == ServerType.StandardServer and flag == true
end

return canShareGameInviteLink