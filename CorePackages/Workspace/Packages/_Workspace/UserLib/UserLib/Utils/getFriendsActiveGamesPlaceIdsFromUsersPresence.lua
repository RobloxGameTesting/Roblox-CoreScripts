local UserLib = script:FindFirstAncestor("UserLib")
local parent = UserLib.Parent

local User = require(UserLib.Models.User)
local WebPresenceMap = require(UserLib.Enum.WebPresenceMap)
local ConvertUniverseIdToString = require(parent.SharedFlags).ConvertUniverseIdToString

game:DefineFastFlag("LuaAppFixActiveGameLoadingCheck", false)

return function(items, object)
	local placeIds = {}

	if game:GetFastFlag("LuaAppFixActiveGameLoadingCheck") and not object:getState().UniversePlaceInfos then
		return placeIds
	end

	for _, item in pairs(items) do
		local universeIdToString = ConvertUniverseIdToString(item.universeId)

		if
			WebPresenceMap[item.userPresenceType] == User.PresenceType.IN_GAME
			and not object:getState().UniversePlaceInfos[universeIdToString]
		then
			table.insert(placeIds, item.placeId)
		end
	end

	return placeIds
end