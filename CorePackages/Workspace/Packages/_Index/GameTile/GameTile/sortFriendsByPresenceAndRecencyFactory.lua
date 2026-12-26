local GameTile = script:FindFirstAncestor("GameTile")
local parent = GameTile.Parent
local userModel = require(parent.UserLib).Models.UserModel

local dict = {
	[userModel.PresenceType.IN_GAME] = 3,
	[userModel.PresenceType.ONLINE] = 2,
	[userModel.PresenceType.IN_STUDIO] = 1,
	[userModel.PresenceType.OFFLINE] = 0,
}

local function useLastOnlineForSort(lastOnline, lastOnline2): boolean -- 1 equivalent call inferred from this helper
	return typeof(lastOnline) == "number" and typeof(lastOnline2) == "number" and lastOnline ~= lastOnline2
end

local function getFriendWeight(p) -- 2 equivalent calls inferred from this helper
	local friendWeight
	if p and p.presence then
		friendWeight = dict[p.presence]
	end
	if friendWeight == nil then
		friendWeight = dict[userModel.PresenceType.OFFLINE]
	end
	return friendWeight
end

return function(key: string)
	return function(p, p2): boolean
		local friendWeight = getFriendWeight(p) -- inferred equivalent call
		local friendWeight2 = getFriendWeight(p2) -- inferred equivalent call
		if friendWeight == friendWeight2 then
			if p.presence ~= userModel.PresenceType.OFFLINE and useLastOnlineForSort(p.lastOnline, p2.lastOnline) then -- inferred equivalent call
				return p.lastOnline > p2.lastOnline
			end
			local v = p[key] or ""
			local v2 = p2[key] or ""
			return v:lower() < v2:lower()
		end

		return friendWeight > friendWeight2
	end
end