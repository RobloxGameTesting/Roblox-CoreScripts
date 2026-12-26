local DataHydration = script:FindFirstAncestor("DataHydration")

local Promise = require(DataHydration.Parent.Promise)

local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)

local playtestersRequests = require(script.Parent.playtestersRequests)
local PrivatePlaytestersStoreTypes = require(script.Parent.PrivatePlaytestersStoreTypes)
local createPlayersGetterCache = require(script.Parent.createPlayersGetterCache)
local FFlagBuildExperiencePlaytesterEligibleRetry = require(script.Parent.FFlagBuildExperiencePlaytesterEligibleRetry)

local function splitAddResult(items, list)
	local added = {}
	local rejected = {}
	for _, item in items do
		if table.find(list, item) ~= nil then
			table.insert(added, item)
		else
			table.insert(rejected, item)
		end
	end
	return { added = added, rejected = rejected }
end

local function isSafetyCheckFailure(p): boolean -- 1 equivalent call inferred from this helper
	if type(p) ~= "table" then
		return false
	end
	return p.responseCode == 51
end

local function createPrivatePlaytestersStore(options)
	local options2 = options or {}
	local v = { network = options2.network, baseUrl = options2.baseUrl }

	local dataCache = createDataCache()

	local playersGetterCache = createPlayersGetterCache()

	local dataResolver = createDataResolver({
		cache = dataCache,
		supportsMultiGet = false,
		replaceItems = true,

		fetchFn = function(p: string, _)
			local number = tonumber(p)
			return playtestersRequests.fetchPlaytesters(number, v)
		end,

		onClear = playersGetterCache.clear,
	})

	local function getAndFetchInvitedPlayers(p: number)
		local fetchItem = dataResolver.getAndFetchItem(tostring(p))
		return {
			players = playersGetterCache.getFor(fetchItem.data),
			status = fetchItem.status,
		}
	end

	local function addEligibleAfterSafetyCheckFailure(p: number, list, rejected, err)
		return playtestersRequests.fetchEligiblePlaytesters(p, rejected, v)
			:andThen(function(list2)
				local list3 = {}
				for _, v2 in rejected do
					if table.find(list2, v2) ~= nil then
						table.insert(list3, v2)
					end
				end
				if #list3 == #rejected then
					return Promise.reject(err)
				end
				if #list3 == 0 then
					dataCache.replaceItem(tostring(p), list)
					return { added = {}, rejected = rejected }
				end

				return playtestersRequests.addPlaytester(p, list3, v)
					:andThen(function(list)
						dataCache.replaceItem(tostring(p), list)
						return splitAddResult(rejected, list)
					end)
			end, function()
				return Promise.reject(err)
			end)
	end

	local function sendInvites(p: number, items, _: string?)
		return playtestersRequests.fetchPlaytesters(p, v):andThen(function(list)
			local clamped = math.max(0, 10 - #list)
			local list2 = {}
			for _, item in items do
				if clamped <= #list2 then
					break
				end
				if table.find(list, item) == nil then
					table.insert(list2, item)
				end
			end

			if #list2 == 0 then
				dataCache.replaceItem(tostring(p), list)
				return Promise.resolve({ added = {}, rejected = {} })
			end

			if FFlagBuildExperiencePlaytesterEligibleRetry then
				return playtestersRequests.addPlaytester(p, list2, v)
					:andThen(function(list)
						dataCache.replaceItem(tostring(p), list)
						return splitAddResult(list2, list)
					end)
					:catch(function(err)
						if not isSafetyCheckFailure(err) then -- inferred equivalent call
							return Promise.reject(err)
						end

						return addEligibleAfterSafetyCheckFailure(p, list, list2, err)
					end)
			end

			return playtestersRequests.addPlaytester(p, list2, v)
				:andThen(function(list)
					dataCache.replaceItem(tostring(p), list)
					local added = {}
					local rejected = {}
					for _, item in list2 do
						if table.find(list, item) ~= nil then
							table.insert(added, item)
						else
							table.insert(rejected, item)
						end
					end
					return { added = added, rejected = rejected }
				end)
		end)
	end

	local function removeInvite(p: number, p2: number)
		return playtestersRequests.removePlaytester(p, p2, v)
			:andThen(function(p3)
				dataCache.replaceItem(tostring(p), p3)
				return p3
			end)
	end

	return {
		MAX_INVITES = 10,
		getAndFetchInvitedPlayers = getAndFetchInvitedPlayers,
		sendInvites = sendInvites,
		removeInvite = removeInvite,
	}
end

return createPrivatePlaytestersStore