local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local Http = require(parent.Http)
local StatusCodes = Http.StatusCodes
local Promise = require(parent.Promise)
local t = require(parent.t)
local UrlBuilder = require(parent.UrlBuilder)
local creatorApiHttp = require(DataHydration.creatorApiHttp)
local MonetizationOptionsTypes = require(script.Parent.MonetizationOptionsTypes)
local fetchGamePassConfig = require(DataHydration.GamePassConfig.fetchGamePassConfig)
local GamePassConfigTypes = require(DataHydration.GamePassConfig.GamePassConfigTypes)

local interface = t.interface({
	status = t.union(t.literal("Disabled"), t.literal("Pending"), t.literal("Accepted")),
})
local err = t.interface({
	errorCode = t.optional(t.string),
	errorMessage = t.optional(t.string),
	field = t.optional(t.string),
	hint = t.optional(t.string),
})
local interface2 = t.interface({
	productId = t.integer,
	error = err,
})
local interface3 = t.interface({ errors = t.array(interface2) })
local interface4 = t.interface({
	gamePassId = t.integer,
	error = err,
})
local interface5 = t.interface({ errors = t.array(interface4) })
local interface6 = t.interface({
	name = t.string,
	isEnabled = t.boolean,
})
local interface7 = t.interface({
	shopId = t.integer,
	entryPoints = t.array(interface6),
})
local interface8 = t.interface({
	shopId = t.integer,
	status = t.union(t.literal("Draft"), t.literal("Active")),
})
local interface9 = t.interface({ shops = t.array(interface7) })
local interface10 = t.interface({ createdCategories = t.array(t.table) })
local interface11 = t.interface({ monetizeExperience = t.boolean })
local interface12 = t.interface({
	status = t.union(t.literal("Invalid"), t.literal("NotMigrated"), t.literal("Migrating"), t.literal("Migrated")),
})
local interface13 = t.interface({
	permissions = t.optional(t.map(t.string, t.boolean)),
})

local function validateResponse(p: string, callback, p2) -- 9 equivalent calls inferred from this helper
	local v, v2 = callback(p2)
	assert(v, `Invalid {p} response: {tostring(v2)}`)
	return p2
end

local function decodeManagedPricingResponse(p)
	return validateResponse("Managed Pricing", interface, p) -- inferred equivalent call
end

local function decodeBulkDeveloperProductUpdateResponse(player)
	return validateResponse("bulk developer product update", interface3, player) -- inferred equivalent call
end

local function decodeBulkGamePassUpdateResponse(gamePassIdSet, p)
	local bulkGamePassUpdateResponse = validateResponse("bulk Game Pass update", interface5, p) -- inferred equivalent call
	local gamePassIdSet2 = {}
	for _, err in bulkGamePassUpdateResponse.errors do
		assert(gamePassIdSet[err.gamePassId], "Bulk Game Pass update error has an unexpected ID")
		assert(not gamePassIdSet2[err.gamePassId], "Bulk Game Pass update error has a duplicate ID")
		gamePassIdSet2[err.gamePassId] = true
	end
	return bulkGamePassUpdateResponse
end

local function decodeCreatedShop(p)
	return validateResponse("created Shop", interface8, p) -- inferred equivalent call
end

local function decodeShopListResponse(p)
	return validateResponse("Shop list", interface9, p) -- inferred equivalent call
end

local function decodeUniversePermissionResponse(p)
	local result = validateResponse("universe permission", interface11, p) -- inferred equivalent call
	return { canMonetize = result.monetizeExperience }
end

local function decodeGroupMigrationResponse(p)
	return validateResponse("group migration", interface12, p) -- inferred equivalent call
end

local function decodeGroupPermissionResponse(p)
	local result = validateResponse("group permission", interface13, p) -- inferred equivalent call
	return { canMonetize = result.permissions ~= nil and result.permissions.canMonetize == true }
end

local function decodeBatchUpdateShopItemsResponse(p)
	return validateResponse("Shop item update", interface10, p) -- inferred equivalent call
end

local function decodeEmptyResponse(_)
	return nil
end

local function transportOptions(options)
	local options2 = options or {}
	return {
		network = options2.network,
		readNetwork = options2.readNetwork,
		mutatingNetwork = options2.mutatingNetwork,
		baseUrl = options2.baseUrl,
		retryReads = false,
	}
end

local function resolveBase(options) -- 8 equivalent calls inferred from this helper
	return creatorApiHttp.baseUrl(transportOptions(options))
end

local function get(key: string, p: string, options, callback) -- 1 equivalent call inferred from this helper
	return creatorApiHttp.get(transportOptions(options), key, p, callback)
end

local function mutate(p: string, text: string, p2, p3: string, options, callback) -- 2 equivalent calls inferred from this helper
	local transportOptions2 = transportOptions(options)
	return creatorApiHttp.json(
		creatorApiHttp.mutatingNetwork(transportOptions2),
		p,
		text,
		p2,
		p3,
		creatorApiHttp.jsonDecoder(callback)
	)
end

local FetchMonetizationOptions = {}

function FetchMonetizationOptions.getManagedPricing(p: number, options)
	local base = resolveBase(options) -- inferred equivalent call
	return get(
		("%s/price-configuration-api/v1/universes/%d/managed-pricing"):format(base, p),
		"monetization-options.managed-pricing.get",
		options,
		decodeManagedPricingResponse
	)
end

function FetchMonetizationOptions.acceptManagedPricing(p: number, options)
	local base = resolveBase(options) -- inferred equivalent call
	return mutate(
		"POST",
		("%s/price-configuration-api/v1/universes/%d/managed-pricing:accept"):format(base, p),
		nil,
		"monetization-options.managed-pricing.accept",
		options,
		decodeEmptyResponse
	)
end

function FetchMonetizationOptions.updateDeveloperProductsManagedPricing(
	p: number,
	productIds,
	isManagedPricingEnabled: boolean,
	options
)
	local base = resolveBase(options) -- inferred equivalent call
	local errors = {}
	local sum = 1

	local function updateNextBatch()
		local developerProductUpdates = {}
		for i = sum, math.min(sum + 30 - 1, #productIds) do
			table.insert(developerProductUpdates, {
				productId = productIds[i],
				changedProperties = { isManagedPricingEnabled = isManagedPricingEnabled },
			})
		end
		if #developerProductUpdates == 0 then
			return Promise.resolve({ errors = errors })
		end
		sum += #developerProductUpdates

		return mutate("PATCH", ("%s/developer-products/v1/universes/%d/developer-products"):format(base, p), { -- inferred equivalent call
			developerProductUpdates = developerProductUpdates,
		}, "monetization-options.managed-pricing.update-products", options, decodeBulkDeveloperProductUpdateResponse):andThen(function(p)
			for _, err in p.errors or {} do
				table.insert(errors, err)
			end
			return updateNextBatch()
		end)
	end
	return updateNextBatch()
end

local function bulkUpdateGamePasses(p: number, p2, p3: string, changedProperties, callback, p4: string, options)
	local base = resolveBase(options) -- inferred equivalent call
	local clone = table.clone(p2)
	local v = { baseUrl = base, network = creatorApiHttp.readNetwork(transportOptions(options)) }
	local errors = {}
	local results = {}
	local start = 1
	local err = table.freeze({ errorMessage = "The local user changed while the bulk Game Pass request was running" })
	local function isRequestCurrent() -- 4 equivalent calls inferred from this helper
		return options == nil or options.isRequestCurrent == nil or options.isRequestCurrent()
	end
	local function appendSessionChanged(gamePassIds, byGamePassId)
		for _, gamePassId in gamePassIds do
			local v = if byGamePassId ~= nil then byGamePassId[gamePassId] else nil
			table.insert(
				results,
				if v ~= nil then {
					gamePassId = gamePassId,
					status = "failed",
					reason = "service_error",
					error = v.error,
				} else {
					gamePassId = gamePassId,
					status = "unverified",
					reason = "session_changed",
					error = err,
				}
			)
		end
	end
	local function updateNextBatch()
		if not isRequestCurrent() then -- inferred equivalent call
			local list = {}
			for i = start, #clone do
				table.insert(list, clone[i])
			end
			start = #clone + 1
			appendSessionChanged(list)
			return Promise.resolve({ errors = errors, results = results })
		end
		local gamePassUpdates = {}
		local list = {}
		for i = start, math.min(start + 30 - 1, #clone) do
			table.insert(list, clone[i])
			table.insert(gamePassUpdates, {
				gamePassId = clone[i],
				changedPropertyNames = { p3 },
				changedProperties = changedProperties,
			})
		end
		if #gamePassUpdates == 0 then
			return Promise.resolve({ errors = errors, results = results })
		end
		start += #gamePassUpdates
		local gamePassIdSet = {}
		for _, gamePassUpdate in gamePassUpdates do
			gamePassIdSet[gamePassUpdate.gamePassId] = true
		end
		local function readBack(p5, mutationError)
			local errorsByGamePassId = {}
			local gamePassIds = {}
			if p5 ~= nil then
				for _, err in p5.errors do
					table.insert(errors, err)
					errorsByGamePassId[err.gamePassId] = err
				end
			end
			for _, gamePassUpdate in gamePassUpdates do
				if errorsByGamePassId[gamePassUpdate.gamePassId] == nil then
					table.insert(gamePassIds, gamePassUpdate.gamePassId)
				end
			end

			if not isRequestCurrent() then -- inferred equivalent call
				appendSessionChanged(list, errorsByGamePassId)
				return updateNextBatch()
			end
			return fetchGamePassConfig.batchGet(p, gamePassIds, v):andThen(function(p)
				if not isRequestCurrent() then -- inferred equivalent call
					appendSessionChanged(list, errorsByGamePassId)
					return updateNextBatch()
				end
				local gamePassesByGamePassId = {}
				for _, gamePass in p.gamePasses do
					gamePassesByGamePassId[gamePass.gamePassId] = gamePass
				end
				for _, gamePassUpdate in gamePassUpdates do
					local gamePassId = gamePassUpdate.gamePassId
					local err = errorsByGamePassId[gamePassId]
					local config = gamePassesByGamePassId[gamePassId]
					if err ~= nil then
						table.insert(results, {
							gamePassId = gamePassId,
							status = "failed",
							reason = "service_error",
							error = err.error,
						})
					elseif config == nil then
						table.insert(results, {
							gamePassId = gamePassId,
							status = "unverified",
							reason = "readback_failed",
							mutationError = mutationError,
						})
					else
						local result = callback(config)
						table.insert(results, {
							gamePassId = gamePassId,
							status = result and "confirmed" or "unverified",
							reason = if result then nil else "readback_mismatch",
							config = config,
							mutationError = mutationError,
						})
					end
				end
				return updateNextBatch()
			end, function(err)
				if not isRequestCurrent() then -- inferred equivalent call
					appendSessionChanged(list, errorsByGamePassId)
					return updateNextBatch()
				end
				for _, gamePassUpdate in gamePassUpdates do
					local err2 = errorsByGamePassId[gamePassUpdate.gamePassId]
					table.insert(
						results,
						if err2 ~= nil then {
							gamePassId = gamePassUpdate.gamePassId,
							status = "failed",
							reason = "service_error",
							error = err2.error,
						} else {
							gamePassId = gamePassUpdate.gamePassId,
							status = "unverified",
							reason = "readback_failed",
							error = err,
							mutationError = mutationError,
						}
					)
				end

				return updateNextBatch()
			end)
		end

		return mutate("POST", ("%s/game-passes/v1/game-passes/universes/%d/bulk-update"):format(base, p), { -- inferred equivalent call
			gamePassUpdates = gamePassUpdates,
		}, p4, options, function(p)
			return decodeBulkGamePassUpdateResponse(gamePassIdSet, p)
		end):andThen(function(p)
			return readBack(p, nil)
		end, function(err)
			local responseCode = if typeof(err) == "table" then err.responseCode else nil
			if
				responseCode ~= nil
				and responseCode >= StatusCodes.BAD_REQUEST
				and responseCode < StatusCodes.INTERNAL_SERVER_ERROR
				and responseCode ~= StatusCodes.REQUEST_TIMEOUT
			then
				local flag = responseCode == StatusCodes.UNAUTHORIZED
					or responseCode == StatusCodes.FORBIDDEN
					or responseCode == StatusCodes.TOO_MANY_REQUESTS
				local limit = if flag then #clone else start - 1
				for i = start - #gamePassUpdates, limit do
					table.insert(results, {
						gamePassId = clone[i],
						status = "failed",
						reason = "service_error",
						error = err,
					})
				end

				if flag then
					return { errors = errors, results = results }
				end
				return updateNextBatch()
			end
			return readBack(nil, err)
		end)
	end
	return updateNextBatch()
end

function FetchMonetizationOptions.updateGamePassesManagedPricing(p: number, p2, managedPricing: boolean, options)
	return bulkUpdateGamePasses(
		p,
		p2,
		"ManagedPricing",
		{ ManagedPricing = managedPricing },
		function(p)
			return p.isManagedPricingEnabled == managedPricing
		end,
		"monetization-options.managed-pricing.update-game-passes",
		options
	)
end

function FetchMonetizationOptions.updateGamePassesArchived(p: number, p2, archived: boolean, options)
	return bulkUpdateGamePasses(
		p,
		p2,
		"Archived",
		{ Archived = archived },
		function(p)
			return p.isArchived == archived and (not archived or p.isForSale == false)
		end,
		"monetization-options.archive.update-game-passes",
		options
	)
end

function FetchMonetizationOptions.listShops(scopescopeId: number, options)
	local base = resolveBase(options) -- inferred equivalent call
	local queryString = UrlBuilder.UrlBuilder.addQueryString(("%s/shops-api/v1/shops"):format(base), {
		["scope.type"] = "Universe",
		["scope.scopeId"] = tostring(scopescopeId),
	})
	return get(queryString, "monetization-options.shops.list", options, decodeShopListResponse)
end

function FetchMonetizationOptions.createShop(scopeId: number, isEnabled: boolean, options)
	local base = resolveBase(options) -- inferred equivalent call
	return mutate("POST", ("%s/shops-api/v1/shops"):format(base), {
		scope = { type = "Universe", scopeId = tostring(scopeId) },
		entryPoints = { { name = "InExperienceGlobalIconEnabled", isEnabled = isEnabled } },
	}, "monetization-options.shops.create", options, decodeCreatedShop)
end

function FetchMonetizationOptions.setShopGlobalIcon(p: number, isEnabled: boolean, options)
	local base = resolveBase(options) -- inferred equivalent call
	return mutate("PATCH", ("%s/shops-api/v1/shops/%d/items"):format(base, p), {
		changedEntryPoints = { { name = "InExperienceGlobalIconEnabled", isEnabled = isEnabled } },
	}, "monetization-options.shops.update-global-icon", options, decodeBatchUpdateShopItemsResponse)
end

function FetchMonetizationOptions.getMonetizationPermission(p: number, kind: string, p2: number?, options)
	local base = resolveBase(options) -- inferred equivalent call
	if kind ~= "Group" or p2 == nil then
		return get(
			("%s/orgs/v2/universes/%d/permissions/resolved"):format(base, p),
			"monetization-options.permission.universe",
			options,
			decodeUniversePermissionResponse
		)
	end

	local url = options and options.groupsBaseUrl or Http.Url.GROUPS_URL
	local function getLegacyPermission()
		return get(
			("%s/orgs/v2/universes/%d/permissions/resolved"):format(base, p),
			"monetization-options.permission.universe",
			options,
			decodeUniversePermissionResponse
		)
	end

	local result = get( -- inferred equivalent call
		("%sv1/groups/%d/migration"):format(url, p2),
		"monetization-options.permission.group-migration",
		options,
		decodeGroupMigrationResponse
	):catch(function(err)
		if type(err) == "table" and err.responseCode == 409 then
			return { status = "NotMigrated" }
		end
		return Promise.reject(err)
	end)

	return result:andThen(function(p3)
		if p3.status ~= "Migrated" then
			return getLegacyPermission()
		end
		return get(
			("%sv2/groups/%d/universes/%d/permissions/resolved"):format(url, p2, p),
			"monetization-options.permission.group",
			options,
			decodeGroupPermissionResponse
		)
	end)
end

return FetchMonetizationOptions