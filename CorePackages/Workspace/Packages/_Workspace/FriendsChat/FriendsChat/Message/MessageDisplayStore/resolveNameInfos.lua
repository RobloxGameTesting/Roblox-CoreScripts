local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local UserProfiles = require(parent.UserProfiles)
local UserProfileStore = UserProfiles.Stores.UserProfileStore

local NameInfo = require(script.Parent.NameInfo)

local function resolveProfileNameInfo(p, p2)
	if p == nil or p.names == nil then
		return { name = nil, username = nil }
	end
	local getCombinedName = p.names.getCombinedName
	local getDisplayName = p.names.getDisplayName
	local getUsername = p.names.getUsername
	local username = if getUsername then getUsername(p2) else nil

	local combinedName = if getCombinedName then getCombinedName(p2) else nil
	local displayName = if getDisplayName then getDisplayName(p2) else nil
	local name
	if combinedName ~= nil and combinedName ~= "" then
		name = combinedName
	elseif displayName ~= nil and displayName ~= "" then
		name = displayName
	else
		name = username
	end

	return {
		name = name,
		username = username,
	}
end

local function resolveNameInfos(items, p)
	local list = {}
	local set = {}
	local texts = {}
	for _, item in items do
		if not set[item] then
			set[item] = true
			table.insert(list, item)
			table.insert(texts, tostring(item))
		end
	end

	local result = UserProfileStore.get().fetchNamesByUserIds(texts)(p)
	local data = if result and result.data then result.data else {}

	local profileNameInfos = {}
	for k, item in list do
		profileNameInfos[item] = resolveProfileNameInfo(data[k], p)
	end
	return profileNameInfos
end

return resolveNameInfos