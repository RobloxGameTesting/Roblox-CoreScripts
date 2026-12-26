local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)

local UserModel = dependencies.UserModel

local function getConversationGameId(p, p2, byParticipant)
	if p.pinnedGame and p.pinnedGame.universeId then
		return tostring(p.pinnedGame.universeId)
	end

	local valuesByKey = {}
	for _, participant in pairs(p.participants or {}) do
		local entry = byParticipant[participant]
		if
			entry ~= nil
			and participant ~= p2
			and entry.presence == UserModel.PresenceType.IN_GAME
			and entry.rootPlaceId
		then
			valuesByKey[entry.rootPlaceId] = valuesByKey[entry.rootPlaceId] or 0
			valuesByKey[entry.rootPlaceId] = valuesByKey[entry.rootPlaceId] + 1
		end
	end

	local foundKey
	local maxValue = 0
	for k, value in pairs(valuesByKey) do
		if value > maxValue then
			foundKey = k
			maxValue = value
		end
	end

	return foundKey and tostring(foundKey) or nil
end

return getConversationGameId