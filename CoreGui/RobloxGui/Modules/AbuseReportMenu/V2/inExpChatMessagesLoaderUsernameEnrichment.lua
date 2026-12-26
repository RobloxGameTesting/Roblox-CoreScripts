local CorePackages = game:GetService("CorePackages")

local Promise = require(CorePackages.Packages.Promise)
local UserProfiles = require(CorePackages.Workspace.Packages.UserProfiles)

local UserProfileStore = UserProfiles.Stores.UserProfileStore

local function collectUserIdsMissingUsername(items)
	local userIdSet = {}
	local userIds = {}

	for _, item in items do
		for _, item2 in item.items do
			local meta = item2.meta
			local userId = meta and meta.userId
			local username = meta and meta.username
			if userId and userId ~= "0" and (not username or username == "") and not userIdSet[userId] then
				userIdSet[userId] = true
				table.insert(userIds, userId)
			end
		end
	end

	return userIds
end

local function enrichGroupsWithProfileUsernames(items, data)
	local usernamesByUserId = {}

	for _, v in data do
		local username = v.names.getUsername(false)
		if username and #username > 0 then
			usernamesByUserId[v.userId] = username
		end
	end

	for _, item in items do
		for _, item2 in item.items do
			local meta = item2.meta
			if meta and (not meta.username or meta.username == "") then
				local username = usernamesByUserId[meta.userId]
				if username then
					meta.username = username
				end
			end
		end
	end
end

local function enrichMissingUsernames(items)
	local userIdsMissingUsername = collectUserIdsMissingUsername(items)
	if #userIdsMissingUsername == 0 then
		return Promise.resolve(items)
	end

	return Promise.new(function(resolve)
		UserProfileStore.get().fetchNamesByUserIds(userIdsMissingUsername, function(p)
			if p.status == "success" and p.data then
				enrichGroupsWithProfileUsernames(items, p.data)
				resolve(items)
			elseif p.status == "failed" then
				resolve(items)
			end
		end)
	end)
end

return {
	collectUserIdsMissingUsername = collectUserIdsMissingUsername,
	enrichGroupsWithProfileUsernames = enrichGroupsWithProfileUsernames,
	enrichMissingUsernames = enrichMissingUsernames,
}