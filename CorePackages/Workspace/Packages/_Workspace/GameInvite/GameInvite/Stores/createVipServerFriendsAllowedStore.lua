local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent

local DataHydration = require(parent.DataHydration)
local HttpClient = require(parent.HttpClient)
local Promise = require(parent.Promise)
local Url = require(parent.Http).Url

local function membersUrl(p): string -- 3 equivalent calls inferred from this helper
	return `{Url.APIS_URL}private-servers-api-v2/v2/private-servers/{p}/members`
end

local function decodeFriendsAllowed(p) -- 1 equivalent call inferred from this helper
	local friendsAllowed = if type(p) == "table" then p.friendsAllowed else nil
	if type(friendsAllowed) ~= "boolean" then
		error("VIP server permissions have no friendsAllowed", 0)
	end
	return friendsAllowed
end

local function decodePermissions(p)
	local friendsAllowed = decodeFriendsAllowed(p) -- inferred equivalent call
	local memberUserIds = p.memberUserIds
	if type(memberUserIds) ~= "table" then
		error("VIP server permissions have no memberUserIds", 0)
	end
	return {
		friendsAllowed = friendsAllowed,
		memberUserIds = memberUserIds,
	}
end

local function decodeAddOutcome(userId: number) -- 1 equivalent call inferred from this helper
	return function(p)
		local add = if type(p) == "table" then p.add else nil
		if type(add) == "table" then
			for _, v in add do
				if v.userId == userId and type(v.outcome) == "string" then
					return v.outcome
				end
			end
		end
		error(`VIP server member add has no outcome for {userId}`, 0)
	end
end

local function createVipServerFriendsAllowedStore(player)
	local network = if player then player.network else nil

	local dataResolver = DataHydration.createDataResolver({
		cache = DataHydration.createDataCache(),
		supportsMultiGet = false,
		supportsMutations = true,
		fetchFn = function(p: string, _)
			return HttpClient.asPromise(HttpClient.fetch({
				method = "GET",
				url = membersUrl(p), -- inferred equivalent call
				analyticsKey = "private-servers-api-v2.members.get",
				network = network,
				decode = decodePermissions,
			}))
		end,
	})

	local function setFriendsAllowed(p: number, friendsAllowed: boolean)
		local text = tostring(p)
		dataResolver.setMutation(text, { friendsAllowed = friendsAllowed })

		return HttpClient.asPromise(HttpClient.fetch({
			method = "PATCH",
			url = membersUrl(p), -- inferred equivalent call
			analyticsKey = "private-servers-api-v2.members.patch",
			body = { friendsAllowed = friendsAllowed },
			network = network,
			decode = decodeFriendsAllowed,
		})):andThen(function(friendsAllowed: boolean): boolean
			dataResolver.setMutation(text, { friendsAllowed = friendsAllowed })
			dataResolver.commitMutation(text)
			return friendsAllowed
		end, function(err)
			dataResolver.clearMutation(text)
			return Promise.reject(err)
		end)
	end

	local dict = {}

	local function needsMemberAdd(p: number, memberUserId: number): boolean
		local text = tostring(p)
		local data = dataResolver.getOptimisticCachedItem(text).data(false)
		local entry = dict[text]
		if data == nil or data.friendsAllowed or data.memberUserIds == nil or entry and entry[memberUserId] then
			return false
		end
		return table.find(data.memberUserIds, memberUserId) == nil
	end

	local function addMember(p: number, userId: number)
		return HttpClient.asPromise(HttpClient.fetch({
			method = "PATCH",
			url = membersUrl(p), -- inferred equivalent call
			analyticsKey = "private-servers-api-v2.members.patch",
			body = { add = { userId } },
			network = network,
			decode = decodeAddOutcome(userId), -- inferred equivalent call
		})):andThen(function(kind: string)
			if kind ~= "Added" and kind ~= "AlreadyMember" then
				return Promise.reject(`VIP server member add returned {kind}`)
			end
			local text = tostring(p)
			dict[text] = dict[text] or {}
			dict[text][userId] = true
			return nil
		end)
	end

	return {
		getAndFetchFriendsAllowed = function(p: number)
			local optimisticAndFetchItem = dataResolver.getOptimisticAndFetchItem(tostring(p), function()
				return true
			end)
			return optimisticAndFetchItem
		end,
		setFriendsAllowed = setFriendsAllowed,
		needsMemberAdd = needsMemberAdd,
		addMember = addMember,
		dispose = dataResolver.dispose,
	}
end

return createVipServerFriendsAllowedStore