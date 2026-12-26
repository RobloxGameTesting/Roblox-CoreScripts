local Players = game:GetService("Players")

local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local createDataCache = require(DataHydration.createDataCache)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local Signals = require(parent.Signals)
local getLocalPlayerUserId = require(DataHydration.DataHydrationUtils).getLocalPlayerUserId
local observeLocalPlayerUserId = require(DataHydration.DataHydrationUtils).observeLocalPlayerUserId

local defineFastInt = game:DefineFastInt("UserProfileNamesRetryCount", 3)

local dataCache = createDataCache()

local byUserId = {}

local lastLocalPlayerUserId = getLocalPlayerUserId()
Players:GetPropertyChangedSignal("LocalPlayer"):Connect(function()
	local localPlayerUserId = getLocalPlayerUserId()
	if localPlayerUserId ~= lastLocalPlayerUserId then
		lastLocalPlayerUserId = localPlayerUserId
		table.clear(byUserId)
	end
end)

local namesStatusCache
local dict = {}
local set = {}

local count = 0

local function getNamesStatusCache()
	if namesStatusCache == nil then
		local dataCache = createDataCache(nil, nil, { observeLocalUser = false })
		namesStatusCache = dataCache
		observeLocalPlayerUserId(function()
			count += 1
			table.clear(dict)
			table.clear(set)
			dataCache.clear()
		end)
	end
	return namesStatusCache
end

local UserProfileStore
local function getUserProfileStore() -- 4 equivalent calls inferred from this helper
	if not UserProfileStore then
		UserProfileStore = require(parent.UserProfiles.Stores).UserProfileStore
	end
	return UserProfileStore
end

local function getProfileModel(p: string) -- 3 equivalent calls inferred from this helper
	return (getUserProfileStore().get().getProfileByUserId(p)) -- inferred equivalent call
end

local function getStatusAndFetch(p: string)
	local item, v = dataCache.getItem(p)
	if v then
		getUserProfileStore().get().fetchNamesByUserIds({ p }, function(p2) -- inferred equivalent call
			if p2.status == "success" then
				dataCache.replaceItem(p, true)
			elseif p2.status == "failed" then
				dataCache.markItemsAsFailed({ p })
			end
		end)
	end
	return item, v
end

local function resolveUserProfileField(profileModel, kind: string, p)
	if kind == "userId" then
		return tonumber(profileModel.userId)
	elseif kind == "username" then
		return profileModel.names.getUsername(p)
	elseif kind == "displayName" then
		return profileModel.names.getDisplayName(p)
	elseif kind == "isVerified" then
		return if profileModel.getIsVerified ~= nil then profileModel.getIsVerified(p) else nil
	end
	return nil
end

local function resolveField(_: string, list, p: string, p2, _: boolean?)
	if #list < 2 then
		return nil, nil
	end

	local text = tostring(p)
	local statusAndFetch = getStatusAndFetch(text)
	local status = statusAndFetch.status(p2)

	if status ~= DataHydrationTypes.DataStatus.Ready then
		return nil, status
	end
	local profileModel = getProfileModel(text) -- inferred equivalent call
	if not profileModel then
		return nil, status
	end

	local item = list[2]
	return resolveUserProfileField(profileModel, item, p2), status
end

local function getAndFetchUserInfo(p)
	local userId = tostring(p)
	local entry = byUserId[userId]
	if entry ~= nil then
		return entry
	end

	local computed = Signals.createComputed(function(p)
		local statusAndFetch = getStatusAndFetch(userId)
		return statusAndFetch.status(p)
	end)

	local computed2 = Signals.createComputed(function(p)
		if computed(p) ~= DataHydrationTypes.DataStatus.Ready then
			return nil
		end
		local profileModel = getProfileModel(userId) -- inferred equivalent call
		local v

		if profileModel == nil then
			v = nil
		else
			v = {
				userId = tonumber(userId),
				displayName = profileModel.names.getDisplayName(p),
				username = profileModel.names.getUsername(p),
				hasVerifiedBadge = profileModel.getIsVerified ~= nil and profileModel.getIsVerified(p),
			}
		end

		return v
	end)

	local v = { info = computed2, status = computed }
	byUserId[userId] = v
	return v
end

local function fetchNamesWithRetries(text: string, p: number, count2: number)
	if count2 ~= count then
		return
	end
	set[text] = true
	getUserProfileStore().get().fetchNamesByUserIds({ text }, function(p2) -- inferred equivalent call
		if count2 ~= count then
			return
		end
		if p2.status == "success" then
			set[text] = nil
			getNamesStatusCache().replaceItem(text, true)
		elseif p2.status == "failed" then
			if p < defineFastInt then
				task.delay(2 ^ p + math.random(), fetchNamesWithRetries, text, p + 1, count2)
			else
				set[text] = nil
				getNamesStatusCache().markItemsAsFailed({ text })
			end
		end
	end)
end

local function getAndFetchUserNames(item)
	local text = tostring(item)
	local entry = dict[text]
	if entry ~= nil then
		return entry
	end

	local computed = Signals.createComputed(function(p)
		local item, v = getNamesStatusCache().getItem(text)
		if v and not set[text] then
			fetchNamesWithRetries(text, 0, count)
		end
		return item.status(p)
	end)

	local computed2 = Signals.createComputed(function(p)
		if computed(p) ~= DataHydrationTypes.DataStatus.Ready then
			return nil
		end
		local profileModel = getProfileModel(text) -- inferred equivalent call
		if profileModel ~= nil then
			return {
				combinedName = profileModel.names.getCombinedName(p),
				username = profileModel.names.getUsername(p),
			}
		end
		return nil
	end)

	local v = { names = computed2, status = computed }
	dict[text] = v
	return v
end

local function nonEmpty(kind: string?): string? -- 2 equivalent calls inferred from this helper
	return if kind ~= "" then kind else nil
end

local function getAndFetchUserNamesByUserIds(items)
	local fetchUserNames = {}
	for _, item in items do
		if tonumber(item) ~= nil then
			fetchUserNames[item] = getAndFetchUserNames(item)
		end
	end

	return Signals.createComputed(function(p)
		local status = DataHydrationTypes.DataStatus.Ready
		local namesByUserId = {}
		for k, fetchUserName in fetchUserNames do
			local status2 = fetchUserName.status(p)
			if status2 == DataHydrationTypes.DataStatus.NotReady then
				status = DataHydrationTypes.DataStatus.NotReady
			elseif
				status2 == DataHydrationTypes.DataStatus.Failed
				and status == DataHydrationTypes.DataStatus.Ready
			then
				status = DataHydrationTypes.DataStatus.Failed
			end

			local names = fetchUserName.names(p)
			if names then
				namesByUserId[k] = {
					combinedName = nonEmpty(names.combinedName), -- inferred equivalent call
					username = nonEmpty(names.username), -- inferred equivalent call
				}
			end
		end
		return {
			status = status,
			namesByUserId = namesByUserId,
		}
	end)
end

local function updateFromHydration(items)
	getUserProfileStore().get().updateFromHydration(items) -- inferred equivalent call

	local set = {}
	for k, item in items do
		local key = if item.userId ~= nil then tostring(item.userId) else k
		set[key] = true
	end
	dataCache.replaceItems(set)
end

return {
	resolveField = resolveField,
	updateFromHydration = updateFromHydration,
	getAndFetchUserInfo = getAndFetchUserInfo,
	getAndFetchUserNames = getAndFetchUserNames,
	getAndFetchUserNamesByUserIds = getAndFetchUserNamesByUserIds,
}