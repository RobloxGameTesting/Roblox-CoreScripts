local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local Promise = require(parent.Promise)

local FFlagBuildExperienceMonetizationManageKinds = require(DataHydration.Flags.FFlagBuildExperienceMonetizationManageKinds)
local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local createSingleEntityResolver = require(DataHydration.createSingleEntityResolver)
local DataHydrationUtils = require(DataHydration.DataHydrationUtils)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local getGamePassConfigStore = require(DataHydration.GamePassConfig.getGamePassConfigStore)
local GamePassConfigTypes = require(DataHydration.GamePassConfig.GamePassConfigTypes)
local fetchMonetizationOptions = require(script.Parent.fetchMonetizationOptions)
local MonetizationOptionsTypes = require(script.Parent.MonetizationOptionsTypes)

local err = table.freeze({ errorMessage = "The local user changed while the bulk Game Pass request was running" })

local function updateEntryPoint(p, isEnabled: boolean)
	local clone = table.clone(p)
	local entryPoints = {}
	local flag = false
	for _, entryPoint in p.entryPoints or {} do
		local clone2 = table.clone(entryPoint)
		if clone2.name == "InExperienceGlobalIconEnabled" then
			clone2.isEnabled = isEnabled
			flag = true
		end
		table.insert(entryPoints, clone2)
	end
	if not flag then
		table.insert(entryPoints, {
			name = "InExperienceGlobalIconEnabled",
			isEnabled = isEnabled,
		})
	end
	clone.entryPoints = entryPoints
	return clone
end

local function createMonetizationOptionsStore(options)
	local options2 = options or {}
	local function logError(p: string, p2)
		if options2.logError ~= nil then
			options2.logError(p, p2)
			return
		end
		if typeof(p2) == "table" then
			warn(
				`[MonetizationOptions] {p} request failed (responseCode={tostring(p2.responseCode)}): {tostring(p2.errorMessage)}`
			)

			return
		end
		warn(`[MonetizationOptions] {p} request failed: {tostring(p2)}`)
	end
	local v = {
		network = options2.network,
		readNetwork = options2.readNetwork,
		mutatingNetwork = options2.mutatingNetwork,
		baseUrl = options2.baseUrl,
		groupsBaseUrl = options2.groupsBaseUrl,
	}
	local getLocalPlayerUserId = options2.getLocalPlayerUserId or DataHydrationUtils.getLocalPlayerUserId
	local observeLocalPlayerUserId = options2.observeLocalPlayerUserId or DataHydrationUtils.observeLocalPlayerUserId
	local flag = false
	local generation = 0
	local fn = observeLocalPlayerUserId(function()
		generation += 1
	end)

	local function captureMutationToken()
		local localPlayerUserId = getLocalPlayerUserId()
		if localPlayerUserId == nil then
			return nil, {
				outcome = "failed",
				errorMessage = "A signed-in local user is required for bulk Game Pass mutations.",
			}
		end
		return { generation = generation, userId = localPlayerUserId }, nil
	end

	local function isTokenCurrent(p): boolean -- 3 equivalent calls inferred from this helper
		return not flag and p.generation == generation and p.userId == getLocalPlayerUserId()
	end
	local function isShopQueueCurrent(p): boolean -- 9 equivalent calls inferred from this helper
		return not flag and p.generation == generation and p.userId == getLocalPlayerUserId()
	end

	local function bulkFetchOptions(options)
		return {
			network = v.network,
			readNetwork = v.readNetwork,
			mutatingNetwork = v.mutatingNetwork,
			baseUrl = v.baseUrl,
			groupsBaseUrl = v.groupsBaseUrl,
			isRequestCurrent = function()
				return isTokenCurrent(options) -- inferred equivalent call
			end,
		}
	end

	local function guardBulkGamePassResult(p, object) -- 1 equivalent call inferred from this helper
		return object:andThen(function(p2)
			if isTokenCurrent(p) then -- inferred equivalent call
				return p2
			end
			local result = { errors = p2.errors, results = {} }
			for _, result2 in p2.results do
				local clone = table.clone(result2)
				if result2.status ~= "failed" then
					clone.status = "unverified"
					clone.reason = "session_changed"
					clone.config = nil
					clone.error = err
				end
				table.insert(result.results, clone)
			end
			return result
		end)
	end

	local function runBulkGamePassMutation(list, callback)
		if #list == 0 then
			return callback(v), nil
		end
		local v2, v3 = captureMutationToken()
		if v2 == nil then
			return Promise.reject(v3), nil
		end
		return guardBulkGamePassResult(v2, callback(bulkFetchOptions(v2))), v2 -- inferred equivalent call
	end
	local dict = {}
	local dict2 = {}

	local singleEntityResolver = createSingleEntityResolver(
		function(p: number)
			return fetchMonetizationOptions.getManagedPricing(p, v)
		end,
		{
			resolver = {
				replaceItems = true,
				logError = function(message)
					logError("managed_pricing", message)
				end,
			},
		}
	)
	local singleEntityResolver2 = createSingleEntityResolver(function(p: number)
		return fetchMonetizationOptions.listShops(p, v)
	end, {
		resolver = {
			replaceItems = true,
			logError = function(message)
				logError("shops", message)
			end,
		},
	})
	local dataResolver = createDataResolver({
		cache = createDataCache(),
		supportsMultiGet = false,
		replaceItems = true,

		logError = function(message)
			logError("permission", message)
		end,
		fetchFn = function(key: string, _)
			local entry = dict[key]
			assert(entry ~= nil, "Permission context must be set before fetching")
			return fetchMonetizationOptions.getMonetizationPermission(
				entry.universeId,
				entry.creatorType,
				entry.creatorTargetId,
				v
			)
		end,
	})
	local function permissionKey(universeId: number, creatorType, creatorTargetId: number?): string -- 2 equivalent calls inferred from this helper
		local text = `{universeId}:{creatorType}:{creatorTargetId or 0}`
		dict[text] = {
			universeId = universeId,
			creatorType = creatorType,
			creatorTargetId = creatorTargetId,
		}
		return text
	end

	local function getAndFetchPermission(universeId: number, creatorType, creatorTargetId: number?)
		return dataResolver.getAndFetchItem(permissionKey(universeId, creatorType, creatorTargetId)) -- inferred equivalent call
	end

	local function fetchPermission(universeId: number, creatorType, creatorTargetId: number?)
		return dataResolver.fetchItem(permissionKey(universeId, creatorType, creatorTargetId)) -- inferred equivalent call
	end

	local function acceptManagedPricing(p: number) -- 1 equivalent call inferred from this helper
		return fetchMonetizationOptions.acceptManagedPricing(p, v):andThen(function(p2)
			singleEntityResolver.update(p, { status = "Accepted" })
			return p2
		end)
	end

	local function ensureManagedPricingAccepted(p: number)
		return fetchMonetizationOptions.getManagedPricing(p, v):andThen(function(p2)
			singleEntityResolver.update(p, p2)
			if p2.status == "Accepted" then
				return true
			end
			if p2.status == "Disabled" then
				return Promise.reject("Managed pricing is not available for this experience.")
			end
			return acceptManagedPricing(p):andThen(function() -- inferred equivalent call
				return true
			end)
		end)
	end

	local function readBackShops(key: number, p, p2)
		if p2 ~= nil and (dict2[key] ~= p2 or not isShopQueueCurrent(p2)) then -- inferred equivalent call
			return Promise.reject({ kind = "unverified", error = "Shop write session changed" })
		end

		return fetchMonetizationOptions.listShops(key, v)
			:andThen(function(p)
				if p2 ~= nil and (dict2[key] ~= p2 or not isShopQueueCurrent(p2)) then -- inferred equivalent call
					return Promise.reject({ kind = "unverified", error = "Shop write was reset" })
				end
				singleEntityResolver2.update(key, p)
				return p
			end)
			:catch(function(err)
				if p2 ~= nil and (dict2[key] ~= p2 or not isShopQueueCurrent(p2)) then -- inferred equivalent call
					return Promise.reject({ kind = "unverified", error = err })
				end

				logError("shops_readback", err)
				if p2 ~= nil and p2.overlapped then
					if dict2[key] == p2 then
						singleEntityResolver2.cache.markItemsAsFailed({ tostring(key) })
					end
					return Promise.reject({ kind = "unverified", error = err })
				end
				return p
			end)
	end

	local function performShopGlobalIcon(key: number, isEnabled: boolean, p)
		if dict2[key] ~= p or not isShopQueueCurrent(p) then -- inferred equivalent call
			return Promise.reject({ kind = "unverified", error = "Shop write was reset" })
		end
		local data = singleEntityResolver2.get(key).data(false)
		local shops = if data ~= nil then data.shops else nil
		local shop = if shops ~= nil then shops[1] else nil
		if shop == nil then
			return fetchMonetizationOptions.createShop(key, isEnabled, v)
				:andThen(function(p2)
					local clone = updateEntryPoint({
						shopId = p2.shopId,
						entryPoints = {},
					}, isEnabled)
					local v = { shops = { clone } }
					if dict2[key] ~= p or not isShopQueueCurrent(p) then -- inferred equivalent call
						return Promise.reject({ kind = "unverified", error = "Shop write was reset" })
					end
					singleEntityResolver2.update(key, v)
					return readBackShops(key, v, p)
				end, function(err)
					if dict2[key] ~= p or not isShopQueueCurrent(p) then -- inferred equivalent call
						return Promise.reject({ kind = "unverified", error = err })
					end
					return Promise.reject(err)
				end)
		end

		local result = assert(data, "Shop data must exist before an optimistic update")
		local clone = table.clone(result.shops or {})
		clone[1] = updateEntryPoint(shop, isEnabled)
		local v2 = { shops = clone }
		singleEntityResolver2.update(key, v2)

		return fetchMonetizationOptions.setShopGlobalIcon(shop.shopId, isEnabled, v):andThen(function()
			if not isShopQueueCurrent(p) then -- inferred equivalent call
				return Promise.reject({ kind = "unverified", error = "Shop write session changed" })
			end
			return readBackShops(key, v2, p)
		end, function(err)
			if dict2[key] ~= p or not isShopQueueCurrent(p) then -- inferred equivalent call
				return Promise.reject({ kind = "unverified", error = err })
			end
			singleEntityResolver2.update(key, result)
			return Promise.reject(err)
		end)
	end

	local function setShopGlobalIcon(key: number, isEnabled: boolean)
		local entry = dict2[key]
		if entry ~= nil and not isShopQueueCurrent(entry) then -- inferred equivalent call
			dict2[key] = nil
		end
		local v = dict2[key]
		if v == nil then
			v = {
				tail = Promise.resolve(),
				pending = 0,
				overlapped = false,
				generation = generation,
				userId = getLocalPlayerUserId(),
			}
			dict2[key] = v
		end
		if v.pending > 0 then
			v.overlapped = true
		end
		v.pending += 1
		local promise = v.tail:andThen(function()
			return performShopGlobalIcon(key, isEnabled, v)
		end)
		v.tail = promise:andThen(function()
			v.pending -= 1
			if v.pending == 0 and dict2[key] == v then
				dict2[key] = nil
			end
		end, function()
			v.pending -= 1
			if v.pending == 0 and dict2[key] == v then
				dict2[key] = nil
			end
		end)
		return promise
	end

	local function refreshGamePassInventory(p: number, list, object, p2)
		if #list == 0 then
			return object
		end
		return object:andThen(function(p3)
			if p2 == nil or not isTokenCurrent(p2) then -- inferred equivalent call
				return p3
			end
			local found = false
			for _, result in p3.results do
				if result.status ~= "failed" then
					found = true
					break
				end
			end
			if not found then
				return p3
			end
			local getGamePassConfigStore2
			if options2.getGamePassConfigStore ~= nil then
				getGamePassConfigStore2 = options2.getGamePassConfigStore
			else
				getGamePassConfigStore2 = getGamePassConfigStore
			end

			local gamePassConfigStore = getGamePassConfigStore2()
			if FFlagBuildExperienceMonetizationManageKinds then
				gamePassConfigStore.refetchGamePasses(p)
			else
				gamePassConfigStore.clear()
				gamePassConfigStore.fetchGamePasses(p)
			end
			return p3
		end)
	end

	local function clear()
		singleEntityResolver.clear()
		singleEntityResolver2.clear()
		dataResolver.clear()
		table.clear(dict)
		table.clear(dict2)
	end

	local function dispose()
		flag = true
		generation += 1
		fn()
		singleEntityResolver.dispose()
		singleEntityResolver2.dispose()
		dataResolver.dispose()
		table.clear(dict)
		table.clear(dict2)
	end

	return {
		getManagedPricing = singleEntityResolver.get,
		fetchManagedPricing = singleEntityResolver.fetch,
		getAndFetchManagedPricing = singleEntityResolver.getAndFetch,
		getShops = singleEntityResolver2.get,
		fetchShops = singleEntityResolver2.fetch,
		getAndFetchShops = singleEntityResolver2.getAndFetch,
		getAndFetchPermission = getAndFetchPermission,
		fetchPermission = fetchPermission,
		acceptManagedPricing = acceptManagedPricing,
		ensureManagedPricingAccepted = ensureManagedPricingAccepted,
		updateDeveloperProductsManagedPricing = function(p, p2, p3)
			return fetchMonetizationOptions.updateDeveloperProductsManagedPricing(p, p2, p3, v)
		end,
		updateGamePassesManagedPricing = function(p, list, p2)
			return refreshGamePassInventory(
				p,
				list,
				runBulkGamePassMutation(list, function(p3)
					return fetchMonetizationOptions.updateGamePassesManagedPricing(p, list, p2, p3)
				end)
			)
		end,
		updateGamePassesArchived = function(p, list, p2)
			return refreshGamePassInventory(
				p,
				list,
				runBulkGamePassMutation(list, function(p3)
					return fetchMonetizationOptions.updateGamePassesArchived(p, list, p2, p3)
				end)
			)
		end,
		setShopGlobalIcon = setShopGlobalIcon,
		clear = clear,
		dispose = dispose,
	}
end

return createMonetizationOptionsStore