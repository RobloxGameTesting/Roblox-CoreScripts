local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local StatusCodes = require(parent.Http).StatusCodes
local Promise = require(parent.Promise)

local createSingleEntityResolver = require(DataHydration.createSingleEntityResolver)

local FFlagDataHydrationPreserveIncompleteCatalogResults = require(DataHydration.Flags.FFlagDataHydrationPreserveIncompleteCatalogResults)

local FFlagBuildExperienceMonetizationManageKinds = require(DataHydration.Flags.FFlagBuildExperienceMonetizationManageKinds)
local DataHydrationUtils = require(DataHydration.DataHydrationUtils)
local incompleteListCode = require(script.Parent.incompleteListCode)

local fetchGamePassConfig = require(script.Parent.fetchGamePassConfig)
local isManagedPricingEnabled = require(script.Parent.isManagedPricingEnabled)
local GamePassConfigTypes = require(script.Parent.GamePassConfigTypes)

local v = table.freeze({ errorMessage = "The local user changed while the Game Pass request was running" })

local function createGamePassConfigStore(options)
	local options2 = options or {}
	local v2 = { network = options2.network, baseUrl = options2.baseUrl }
	local getLocalPlayerUserId = options2.getLocalPlayerUserId or DataHydrationUtils.getLocalPlayerUserId
	local observeLocalPlayerUserId = options2.observeLocalPlayerUserId or DataHydrationUtils.observeLocalPlayerUserId

	local flag = false
	local generation = 0

	local function fetchGamePasses(p: number)
		local list = fetchGamePassConfig.list(p, v2)
		if not FFlagDataHydrationPreserveIncompleteCatalogResults then
			return list
		end
		return list:catch(function(data)
			if typeof(data) == "table" and data.code == incompleteListCode then
				return {
					gamePasses = data.gamePasses,
					nextPageToken = data.nextPageToken,
					isIncomplete = true,
				}
			end
			return Promise.reject(data)
		end)
	end

	local singleEntityResolver = createSingleEntityResolver(fetchGamePasses, {
		cache = if FFlagDataHydrationPreserveIncompleteCatalogResults
			then {
				ttlSecondsForItem = function(p): number?
					return if p.isIncomplete then 60 else nil
				end,
			}
			else nil,

		resolver = { replaceItems = true },
	})

	local fn = observeLocalPlayerUserId(function()
		generation += 1
	end)

	local function list(p: number)
		return fetchGamePassConfig.list(p, v2)
	end

	local function get(a: number, b: number)
		return fetchGamePassConfig.get(a, b, v2)
	end

	local function batchGet(p: number, list2)
		if #list2 == 0 then
			return Promise.resolve({ gamePasses = {} })
		end
		return fetchGamePassConfig.batchGet(p, list2, v2)
	end

	local function verificationError(gamePass, text: string, cause) -- 14 equivalent calls inferred from this helper
		return {
			outcome = "unverified",
			errorMessage = (if gamePass ~= nil then `Game pass {gamePass.gamePassId} could not be verified: {text}. ` else `The Game Pass request could not be verified: {text}. `)
				.. "Inspect the existing game pass before retrying. Do not create another game pass.",
			gamePass = gamePass,
			cause = cause,
		}
	end

	local function failedError(gamePassId: number?, p: string, cause) -- 1 equivalent call inferred from this helper
		return {
			outcome = "failed",
			errorMessage = `The Game Pass request was rejected: {p}.`,
			gamePass = if gamePassId ~= nil then { gamePassId = gamePassId } else nil,
			cause = cause,
		}
	end

	local function captureMutationToken(gamePassId: number?) -- 4 equivalent calls inferred from this helper
		local localPlayerUserId = getLocalPlayerUserId()
		if localPlayerUserId == nil then
			return nil, failedError(gamePassId, "a signed-in local user is required") -- inferred equivalent call
		end
		return {
			generation = generation,
			userId = localPlayerUserId,
		}, nil
	end

	local function currentTokenError(p) -- 7 equivalent calls inferred from this helper
		if flag or p.generation ~= generation or p.userId ~= getLocalPlayerUserId() then
			return v
		end
		return nil
	end

	local function refreshInventory(p: number) -- 2 equivalent calls inferred from this helper
		if not flag then
			if FFlagBuildExperienceMonetizationManageKinds then
				singleEntityResolver.refetch(p)
			else
				singleEntityResolver.clear()
				singleEntityResolver.fetch(p)
			end
		end
	end

	local function mutationResult(object, gamePassId: number?) -- 1 equivalent call inferred from this helper
		return object:catch(function(cause)
			if
				typeof(cause) == "table"
				and cause.responseCode ~= nil
				and cause.responseCode >= StatusCodes.BAD_REQUEST
				and cause.responseCode < StatusCodes.INTERNAL_SERVER_ERROR
				and cause.responseCode ~= StatusCodes.REQUEST_TIMEOUT
			then
				return Promise.reject(
					failedError(gamePassId, cause.errorMessage or "the service rejected the write", cause)
				)
			end
			return Promise.reject(
				verificationError( -- inferred equivalent call
					if gamePassId ~= nil then { gamePassId = gamePassId } else nil,
					"the write outcome is unknown",
					cause
				)
			)
		end)
	end

	local function runMutation(p, gamePassId: number?, callback)
		local cause = currentTokenError(p) -- inferred equivalent call
		if cause ~= nil then
			return Promise.reject(failedError(gamePassId, cause.errorMessage, cause))
		end
		return mutationResult(callback(), gamePassId):andThen(function(p2) -- inferred equivalent call
			local cause = currentTokenError(p) -- inferred equivalent call
			if cause ~= nil then
				local gamePass
				if typeof(p2) == "table" and typeof(p2.gamePassId) == "number" then
					gamePass = p2
				elseif gamePassId ~= nil then
					gamePass = { gamePassId = gamePassId }
				end
				return Promise.reject(verificationError(gamePass, "the local user changed after the write", cause)) -- inferred equivalent call
			end

			return p2
		end)
	end

	local function tokenBoundGet(p, p2: number, gamePassId: number)
		local result = currentTokenError(p) -- inferred equivalent call
		if result ~= nil then
			return Promise.reject(result)
		end
		return fetchGamePassConfig.get(p2, gamePassId, v2):andThen(function(p3)
			local result = currentTokenError(p) -- inferred equivalent call
			return if result ~= nil then Promise.reject(result) else p3
		end)
	end

	local function reconcileMutation(p: number, object)
		return object:andThen(function(p2)
			refreshInventory(p) -- inferred equivalent call
			return p2
		end, function(err)
			if typeof(err) == "table" and err.outcome == "unverified" then
				refreshInventory(p) -- inferred equivalent call
			end
			return Promise.reject(err)
		end)
	end

	local function readBackMutation(
		p,
		p2: number,
		gamePassId: number,
		iconAssetId: number?,
		iconAssetId2: number?,
		isForSale: boolean?,
		p3,
		flag: boolean?
	)
		return tokenBoundGet(p, p2, gamePassId):andThen(function(gamePass)
			if iconAssetId ~= nil and gamePass.iconAssetId ~= iconAssetId then
				return Promise.reject(verificationError(gamePass, "the stored icon did not match the returned icon")) -- inferred equivalent call
			end

			if
				iconAssetId2 ~= nil
				and (gamePass.iconAssetId == nil or gamePass.iconAssetId <= 0 or gamePass.iconAssetId == iconAssetId2)
			then
				return Promise.reject(verificationError(gamePass, "the replacement image is not visible yet")) -- inferred equivalent call
			end
			if isForSale ~= nil and gamePass.isForSale ~= isForSale then
				return Promise.reject(verificationError(gamePass, "the sale state does not match the requested state")) -- inferred equivalent call
			end
			if p3 ~= nil then
				for _, v in { "name", "description" } do
					if not flag and p3[v] ~= nil and gamePass[v] ~= p3[v] then
						return Promise.reject(
							verificationError(gamePass, `the stored {v} does not match the request`) -- inferred equivalent call
						)
					end
				end

				if
					p3.isManagedPricingEnabled ~= nil
					and isManagedPricingEnabled(gamePass) ~= p3.isManagedPricingEnabled
				then
					return Promise.reject(verificationError( -- inferred equivalent call
						gamePass,
						"the stored isManagedPricingEnabled does not match the request"
					))
				end

				local priceInformation = gamePass.priceInformation

				if
					p3.priceInRobux ~= nil
					and (priceInformation == nil or priceInformation.defaultPriceInRobux ~= p3.priceInRobux)
				then
					return Promise.reject(verificationError(gamePass, "the stored price does not match the request")) -- inferred equivalent call
				end
			end
			return gamePass
		end, function(cause)
			if cause == v or currentTokenError(p) ~= nil then -- inferred equivalent call
				return Promise.reject(
					verificationError({ gamePassId = gamePassId }, "the local user changed during readback", cause) -- inferred equivalent call
				)
			end
			return Promise.reject(verificationError({ gamePassId = gamePassId }, "the readback failed", cause)) -- inferred equivalent call
		end)
	end

	local function create(p: number, p2)
		local v, v3 = captureMutationToken(nil) -- inferred equivalent call
		if v == nil then
			return Promise.reject(v3)
		end
		local promise = runMutation(v, nil, function()
			return fetchGamePassConfig.create(p, p2, v2)
		end):andThen(function(p3)
			if p2.imageFile ~= nil and (p3.iconAssetId == nil or p3.iconAssetId <= 0) then
				return Promise.reject(
					verificationError( -- inferred equivalent call
						{ gamePassId = p3.gamePassId },
						"the API did not return an uploaded image asset ID"
					)
				)
			end

			return readBackMutation(
				v,
				p,
				p3.gamePassId,
				if p2.imageFile ~= nil then p3.iconAssetId else nil,
				nil,
				p2.isForSale ~= nil and p2.isForSale,
				p2
			)
		end)
		return reconcileMutation(p, promise)
	end

	local function update(p: number, gamePassId: number, p2, p3)
		local v3, v4 = captureMutationToken(gamePassId) -- inferred equivalent call
		if v3 == nil then
			return Promise.reject(v4)
		end
		local function mutate(iconAssetId: number?)
			return runMutation(v3, gamePassId, function()
				return fetchGamePassConfig.update(p, gamePassId, p2, v2)
			end):andThen(function()
				return readBackMutation(
					v3,
					p,
					gamePassId,
					nil,
					iconAssetId,
					p2.isForSale,
					p2,
					p3 ~= nil and p3.acceptModeratedText == true
				)
			end)
		end

		local object = if p2.imageFile ~= nil
			then tokenBoundGet(v3, p, gamePassId):andThen(function(gamePass)
				if gamePass.iconAssetId == nil then
					return Promise.reject({
						outcome = "failed",
						errorMessage = "The existing icon could not be read. No update was sent.",
						gamePass = gamePass,
					})
				end
				return mutate(gamePass.iconAssetId)
			end, function(cause)
				if cause == v or currentTokenError(v3) ~= nil then -- inferred equivalent call
					return Promise.reject(failedError(gamePassId, v.errorMessage, cause))
				end
				return Promise.reject(
					failedError(
						gamePassId,
						cause.errorMessage or "the existing Game Pass could not be read before the update",
						cause
					)
				)
			end)
			else mutate(nil)

		return reconcileMutation(p, object)
	end

	local function activate(p: number, gamePassId: number)
		return update(p, gamePassId, { isForSale = true })
	end
	local function deactivate(p: number, gamePassId: number)
		return update(p, gamePassId, { isForSale = false })
	end
	local function setArchived(p: number, gamePassId: number, isArchived: boolean)
		local v, v3 = captureMutationToken(gamePassId) -- inferred equivalent call
		if v == nil then
			return Promise.reject(v3)
		end
		local promise = runMutation(v, gamePassId, function()
			return fetchGamePassConfig.setArchived(p, gamePassId, isArchived, v2)
		end):andThen(function()
			return readBackMutation(v, p, gamePassId):andThen(function(gamePass)
				if gamePass.isArchived == nil then
					return Promise.reject(verificationError(gamePass, "archiving is not available for this account yet")) -- inferred equivalent call
				end
				if gamePass.isArchived ~= isArchived then
					return Promise.reject(verificationError(gamePass, "the archive state is unchanged")) -- inferred equivalent call
				end
				if isArchived and gamePass.isForSale ~= false then
					return Promise.reject(verificationError(gamePass, "the archived pass was not taken off sale")) -- inferred equivalent call
				end
				return gamePass
			end)
		end)
		return reconcileMutation(p, promise)
	end

	local function removeFromInventory(p: number, gamePassId: number)
		local v3, v4 = captureMutationToken(gamePassId) -- inferred equivalent call
		if v3 == nil then
			return Promise.reject(v4)
		end
		return tokenBoundGet(v3, p, gamePassId):andThen(function()
			return runMutation(v3, gamePassId, function()
				return fetchGamePassConfig.removeFromInventory(gamePassId, v2)
			end)
		end, function(cause)
			if cause == v or currentTokenError(v3) ~= nil then -- inferred equivalent call
				return Promise.reject(failedError(gamePassId, v.errorMessage, cause))
			end

			local flag = typeof(cause) == "table"
				and cause.responseCode ~= nil
				and cause.responseCode >= StatusCodes.BAD_REQUEST
				and cause.responseCode < StatusCodes.INTERNAL_SERVER_ERROR
				and cause.responseCode ~= StatusCodes.REQUEST_TIMEOUT
			return Promise.reject(
				failedError(
					gamePassId,
					flag and "the game pass could not be found in this experience. Nothing was removed"
						or "the game pass could not be read before removing it. Nothing was removed; try again",
					cause
				)
			)
		end)
	end

	local function getSalesLimit(p: number)
		return fetchGamePassConfig.getSalesLimit(p, v2)
	end

	local function clear()
		singleEntityResolver.clear()
	end

	local function dispose()
		flag = true
		generation += 1
		fn()
		singleEntityResolver.dispose()
	end

	return {
		getGamePasses = singleEntityResolver.get,
		fetchGamePasses = singleEntityResolver.fetch,
		refetchGamePasses = singleEntityResolver.refetch,
		getAndFetchGamePasses = singleEntityResolver.getAndFetch,
		getAccountResetGeneration = singleEntityResolver.getAccountResetGeneration,

		list = list,
		get = get,
		batchGet = batchGet,
		create = create,
		update = update,
		activate = activate,
		deactivate = deactivate,
		setArchived = setArchived,
		removeFromInventory = removeFromInventory,
		getSalesLimit = getSalesLimit,
		clear = clear,
		dispose = dispose,
	}
end

return createGamePassConfigStore