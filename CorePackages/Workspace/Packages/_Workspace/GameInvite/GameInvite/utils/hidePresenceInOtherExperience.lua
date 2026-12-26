local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local FriendsMenu = require(parent.FriendsMenu)
local userModel = require(parent.UserLib).Models.UserModel

local function isFriendInCurrentExperience(item, kind: string): boolean -- 1 equivalent call inferred from this helper
	if kind == "" or kind == "0" then
		return false
	end

	local universeId = if item.universeId ~= nil then tostring(item.universeId) else nil
	return item.presence == userModel.PresenceType.IN_GAME and universeId == kind
end

local function hidePresenceInOtherExperience(list, p: string)
	local result = table.create(#list)
	for _, item in list do
		if isFriendInCurrentExperience(item, p) then -- inferred equivalent call
			table.insert(result, item)
		else
			local clone = table.clone(item)
			clone.presence = userModel.PresenceType.OFFLINE
			clone.lastLocation = ""
			table.insert(result, clone)
		end
	end
	return result
end

return hidePresenceInOtherExperience