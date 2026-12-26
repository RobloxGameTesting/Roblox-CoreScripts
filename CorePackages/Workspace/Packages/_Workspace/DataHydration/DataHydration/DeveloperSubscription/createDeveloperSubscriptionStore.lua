local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local StatusCodes = require(parent.Http).StatusCodes
local Promise = require(parent.Promise)

local createSingleEntityResolver = require(DataHydration.createSingleEntityResolver)

local FFlagDataHydrationPreserveIncompleteCatalogResults = require(DataHydration.Flags.FFlagDataHydrationPreserveIncompleteCatalogResults)

local FFlagBuildExperienceMonetizationManageKinds = require(DataHydration.Flags.FFlagBuildExperienceMonetizationManageKinds)
local DataHydrationUtils = require(DataHydration.DataHydrationUtils)

local fetchDeveloperSubscription = require(script.Parent.fetchDeveloperSubscription)
local DeveloperSubscriptionTypes = require(script.Parent.DeveloperSubscriptionTypes)

local v = table.freeze({ errorMessage = "The local user changed while the Developer Subscription request was running" })

local function createDeveloperSubscriptionStore(options)
	local options2 = options or {}
	local v2 = { network = options2.network, baseUrl = options2.baseUrl }
	local getLocalPlayerUserId = options2.getLocalPlayerUserId or DataHydrationUtils.getLocalPlayerUserId
	local observeLocalPlayerUserId = options2.observeLocalPlayerUserId or DataHydrationUtils.observeLocalPlayerUserId

	local generation = 0
	local flag = false
	local function fetchSubscriptions(p: number)
		local list = fetchDeveloperSubscription.list(p, v2)
		if not FFlagDataHydrationPreserveIncompleteCatalogResults then
			return list
		end
		return list:catch(function(data)
			if typeof(data) == "table" and data.code == "IncompleteDeveloperSubscriptionList" then
				return {
					developerSubscriptions = data.developerSubscriptions,
					nextCursor = data.nextCursor,
					isIncomplete = true,
				}
			end
			return Promise.reject(data)
		end)
	end

	local singleEntityResolver = createSingleEntityResolver(fetchSubscriptions, {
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
		return fetchDeveloperSubscription.list(p, v2)
	end

	local function get(p: number, key: string)
		return fetchDeveloperSubscription.get(p, key, v2)
	end

	local function verificationError(id: string?, p: string, subscription, cause) -- 16 equivalent calls inferred from this helper
		return {
			outcome = "unverified",
			errorMessage = `The Developer Subscription request could not be confirmed: {p}. `
				.. "Do not automatically retry the write; inspect existing subscriptions first.",
			subscription = subscription or (if id ~= nil then { id = id } else nil),
			cause = cause,
		}
	end

	local function failedError(id: string?, p: string, cause) -- 5 equivalent calls inferred from this helper
		return {
			outcome = "failed",
			errorMessage = `The Developer Subscription request was rejected: {p}.`,
			subscription = if id ~= nil then { id = id } else nil,
			cause = cause,
		}
	end

	local function captureMutationToken() -- 3 equivalent calls inferred from this helper
		local localPlayerUserId = getLocalPlayerUserId()
		if localPlayerUserId == nil then
			return nil, failedError(nil, "a signed-in local user is required") -- inferred equivalent call
		end
		return {
			generation = generation,
			userId = localPlayerUserId,
		}, nil
	end

	local function isTokenCurrent(p): boolean -- 1 equivalent call inferred from this helper
		return not flag and p.generation == generation and p.userId == getLocalPlayerUserId()
	end

	local function currentTokenError(p) -- 10 equivalent calls inferred from this helper
		if not isTokenCurrent(p) then -- inferred equivalent call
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

	local function mutationResult(object, id: string?) -- 1 equivalent call inferred from this helper
		return object:andThen(function(cause)
			if not cause.success then
				return Promise.reject(
					failedError(
						id,
						`the service returned failureReason {tostring(cause.failureReason)}`,
						cause
					)
				)
			end
			return assert(cause.subscription, "A successful Developer Subscription mutation must return its identity")
		end, function(cause)
			if
				typeof(cause) == "table"
				and cause.responseCode ~= nil
				and cause.responseCode >= StatusCodes.BAD_REQUEST
				and cause.responseCode < StatusCodes.INTERNAL_SERVER_ERROR
				and cause.responseCode ~= StatusCodes.REQUEST_TIMEOUT
			then
				return Promise.reject(
					failedError(id, cause.errorMessage or "the service rejected the write", cause)
				)
			end
			return Promise.reject(verificationError(id, "the write outcome is unknown", nil, cause)) -- inferred equivalent call
		end)
	end

	local function verifyRead(p, callback, callback2, p2: string, id: string)
		local cause = currentTokenError(p) -- inferred equivalent call
		if cause ~= nil then
			return Promise.reject(verificationError(id, "the local user changed during readback", nil, cause)) -- inferred equivalent call
		end

		return callback():andThen(function(subscription)
			local cause = currentTokenError(p) -- inferred equivalent call
			if cause ~= nil then
				return Promise.reject(
					verificationError(id, "the local user changed during readback", nil, cause) -- inferred equivalent call
				)
			end
			if callback2(subscription) then
				return subscription
			end
			return Promise.reject(verificationError(id, p2, subscription)) -- inferred equivalent call
		end, function(cause)
			if cause == v or currentTokenError(p) ~= nil then -- inferred equivalent call
				return Promise.reject(
					verificationError(id, "the local user changed during readback", nil, cause) -- inferred equivalent call
				)
			end
			return Promise.reject(verificationError(id, p2, nil, cause)) -- inferred equivalent call
		end)
	end

	local function tokenBoundGet(p, p2: number, key: string)
		local result = currentTokenError(p) -- inferred equivalent call
		if result ~= nil then
			return Promise.reject(result)
		end
		return fetchDeveloperSubscription.get(p2, key, v2):andThen(function(p3)
			local result = currentTokenError(p) -- inferred equivalent call
			return if result ~= nil then Promise.reject(result) else p3
		end)
	end

	local function withMutationPreflight(p: number, id: string, callback)
		local v, v3 = captureMutationToken() -- inferred equivalent call
		if v == nil then
			return Promise.reject(v3)
		end
		return tokenBoundGet(v, p, id):andThen(function(p)
			local cause = currentTokenError(v) -- inferred equivalent call
			if cause ~= nil then
				return Promise.reject(failedError(id, cause.errorMessage, cause))
			end
			return callback(v, p)
		end, function(cause)
			local errorMessage
			if typeof(cause) == "table" and typeof(cause.errorMessage) == "string" then
				errorMessage = cause.errorMessage
			else
				errorMessage = "the subscription could not be read before the write"
			end

			return Promise.reject(failedError(id, errorMessage, cause))
		end)
	end

	local function runMutation(p, id: string?, callback)
		local cause = currentTokenError(p) -- inferred equivalent call
		if cause ~= nil then
			return Promise.reject(failedError(id, cause.errorMessage, cause))
		end
		return mutationResult(callback(), id):andThen(function(subscription) -- inferred equivalent call
			local cause = currentTokenError(p) -- inferred equivalent call
			if cause ~= nil then
				return (Promise.reject(
					verificationError(id, "the local user changed after the write", subscription, cause) -- inferred equivalent call
				))
			end
			return subscription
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

	local keys = {
		"description",
		"basePriceId",
		"currencyType",
		"priceInRobux",
		"isRegionalPricingEnabled",
	}

	local function readBackMutation(p, p2: number, id: string, p3, flag: boolean, flag2: boolean?)
		return tokenBoundGet(p, p2, id):andThen(function(subscription)
			if flag then
				if subscription.name ~= p3.name then
					return Promise.reject(verificationError(id, "the stored name does not match", subscription)) -- inferred equivalent call
				end
				if subscription.productType ~= p3.productType then
					return Promise.reject(
						verificationError(id, "the stored product type does not match", subscription) -- inferred equivalent call
					)
				end
				if subscription.productStatusType ~= DeveloperSubscriptionTypes.ProductStatusType.Inactive then
					return Promise.reject(
						verificationError(id, "the new subscription is not inactive", subscription) -- inferred equivalent call
					)
				end
			end

			for _, key in keys do
				if (flag2 ~= true or key ~= "description") and p3[key] ~= nil and subscription[key] ~= p3[key] then
					return Promise.reject(
						verificationError(id, `the stored {key} does not match`, subscription) -- inferred equivalent call
					)
				end
			end
			return subscription
		end, function(cause)
			if cause == v or currentTokenError(p) ~= nil then -- inferred equivalent call
				return Promise.reject(
					verificationError(id, "the local user changed during readback", nil, cause) -- inferred equivalent call
				)
			end
			return Promise.reject(verificationError(id, "the authoritative readback failed", nil, cause)) -- inferred equivalent call
		end)
	end

	local function describeError(cause) -- 1 equivalent call inferred from this helper
		if typeof(cause) == "table" and typeof(cause.errorMessage) == "string" then
			return cause.errorMessage
		end
		return tostring(cause)
	end

	local function imageBlocker(id: string, cause) -- 2 equivalent calls inferred from this helper
		local productStatusType = cause.productStatusType

		if
			productStatusType ~= DeveloperSubscriptionTypes.ProductStatusType.Inactive
			and productStatusType ~= DeveloperSubscriptionTypes.ProductStatusType.Active
			and productStatusType ~= DeveloperSubscriptionTypes.ProductStatusType.OffSale
		then
			return failedError(id, "images can only be changed while a subscription is in a stable state", cause) -- inferred equivalent call
		end

		return nil
	end

	local function sendImage(p, p2: number, id: string, imageAssetId: number?, imageFile)
		return runMutation(p, id, function()
			return fetchDeveloperSubscription.uploadImage(p2, id, p.userId, imageFile, v2)
		end):andThen(function()
			return verifyRead(
				p,
				function()
					return tokenBoundGet(p, p2, id)
				end,
				function(p)
					return p.imageAssetId ~= nil and p.imageAssetId > 0 and p.imageAssetId ~= imageAssetId
				end,
				"the uploaded image did not appear in authoritative reads",
				id
			)
		end)
	end

	local function attachImage(p, p2: number, cause, imageFile, p3: string, p4: string)
		local imageBlocker2 = imageBlocker(cause.id, cause) -- inferred equivalent call
		local v
		if imageBlocker2 ~= nil then
			v = Promise.reject(imageBlocker2)
		else
			v = sendImage(p, p2, cause.id, cause.imageAssetId, imageFile)
		end
		return v:catch(function(cause2)
			local subscription
			if typeof(cause2) == "table" and cause2.outcome == "unverified" and cause2.subscription ~= nil then
				subscription = cause2.subscription
			else
				subscription = cause
			end

			return Promise.reject({
				outcome = "unverified",
				errorMessage = `{p3}, but its image could not be attached: {describeError(cause2)} {p4}`, -- inferred equivalent call
				subscription = subscription,
				cause = cause2,
			})
		end)
	end

	local function create(p: number, p2)
		local v, v3 = captureMutationToken() -- inferred equivalent call
		if v == nil then
			return Promise.reject(v3)
		end
		local promise = runMutation(v, nil, function()
			return fetchDeveloperSubscription.create(p, p2, v2)
		end):andThen(function(p3)
			return readBackMutation(v, p, p3.id, p2, true):andThen(function(p4)
				local imageFile = p2.imageFile
				if imageFile == nil then
					return p4
				end
				return attachImage(
					v,
					p,
					p4,
					imageFile,
					"The subscription was created and is inactive",
					"Do not create it again. Retry only the image with an update action."
				)
			end)
		end)
		return reconcileMutation(p, promise)
	end

	local function uploadImage(p: number, id: string, imageFile)
		local object = withMutationPreflight(p, id, function(p2, cause)
			local imageBlocker2 = imageBlocker(id, cause) -- inferred equivalent call
			if imageBlocker2 ~= nil then
				return Promise.reject(imageBlocker2)
			end
			return sendImage(p2, p, id, cause.imageAssetId, imageFile)
		end)
		return reconcileMutation(p, object)
	end

	local function update(p: number, id: string, p2, p3)
		local imageFile = p2.imageFile
		if imageFile ~= nil then
			local found = false
			for _, key in keys do
				if p2[key] ~= nil then
					found = true
					break
				end
			end
			if not found then
				return uploadImage(p, id, imageFile)
			end
		end
		local v, v3 = captureMutationToken() -- inferred equivalent call
		if v == nil then
			return Promise.reject(v3)
		end
		local promise = runMutation(v, id, function()
			return fetchDeveloperSubscription.update(p, id, p2, v2)
		end):andThen(function()
			return readBackMutation(
				v,
				p,
				id,
				p2,
				false,
				p3 ~= nil and p3.acceptModeratedText == true
			):andThen(function(p4)
				if imageFile == nil then
					return p4
				end
				return attachImage(
					v,
					p,
					p4,
					imageFile,
					"The subscription fields were updated",
					"Retry only the image."
				)
			end)
		end)
		return reconcileMutation(p, promise)
	end

	local function activate(p: number, id: string)
		local object = withMutationPreflight(p, id, function(p2, cause)
			if
				cause.productStatusType ~= DeveloperSubscriptionTypes.ProductStatusType.Inactive
				and cause.productStatusType ~= DeveloperSubscriptionTypes.ProductStatusType.OffSale
			then
				return Promise.reject(
					failedError(id, "only an inactive or off-sale subscription can be activated", cause) -- inferred equivalent call
				)
			end
			return runMutation(p2, id, function()
				return fetchDeveloperSubscription.activate(p, id, v2)
			end):andThen(function()
				return verifyRead(
					p2,
					function()
						return tokenBoundGet(p2, p, id)
					end,
					function(p)
						return p.productStatusType == DeveloperSubscriptionTypes.ProductStatusType.Active
					end,
					"the subscription did not become active",
					id
				)
			end)
		end)
		return reconcileMutation(p, object)
	end

	local function deactivate(p: number, id: string, flag: boolean)
		if typeof(flag) ~= "boolean" then
			return Promise.reject(failedError(id, "cancelRenewals must be chosen explicitly")) -- inferred equivalent call
		end
		local object = withMutationPreflight(p, id, function(p2, cause)
			if not flag and cause.productStatusType == DeveloperSubscriptionTypes.ProductStatusType.OffSale then
				return Promise.resolve(cause)
			end

			if
				cause.productStatusType ~= DeveloperSubscriptionTypes.ProductStatusType.Active
				and (not flag or cause.productStatusType ~= DeveloperSubscriptionTypes.ProductStatusType.OffSale)
			then
				return Promise.reject(
					failedError(id, "the subscription cannot be deactivated from its current state", cause) -- inferred equivalent call
				)
			end

			return runMutation(p2, id, function()
				return fetchDeveloperSubscription.deactivate(p, id, flag, v2)
			end):andThen(function()
				return verifyRead(
					p2,
					function()
						return tokenBoundGet(p2, p, id)
					end,
					function(p): boolean
						if flag then
							return p.productStatusType == DeveloperSubscriptionTypes.ProductStatusType.ToBeDeactivated
								or p.productStatusType == DeveloperSubscriptionTypes.ProductStatusType.Inactive
						end
						return p.productStatusType == DeveloperSubscriptionTypes.ProductStatusType.OffSale
					end,
					flag and "the subscription did not begin deactivation" or "the subscription did not go off sale",
					id
				)
			end)
		end)
		return reconcileMutation(p, object)
	end

	local function delete(p: number, id: string)
		local object = withMutationPreflight(p, id, function(p2, cause)
			if cause.productStatusType ~= DeveloperSubscriptionTypes.ProductStatusType.Inactive then
				local text = cause.productStatusType == DeveloperSubscriptionTypes.ProductStatusType.ToBeDeactivated
					and "Wait for the subscription to become inactive before deleting it"
					or "Deactivate the subscription and wait for it to become inactive before deleting it"

				return Promise.reject(failedError(id, text, cause))
			end
			return runMutation(p2, id, function()
				return fetchDeveloperSubscription.delete(p, id, v2)
			end):andThen(function()
				return tokenBoundGet(p2, p, id):andThen(function(subscription)
					if
						subscription.productStatusType ~= DeveloperSubscriptionTypes.ProductStatusType.ToBeDeleted
						and subscription.productStatusType ~= DeveloperSubscriptionTypes.ProductStatusType.Deleted
					then
						return Promise.reject(
							verificationError(id, "the subscription did not enter a deletion state", subscription) -- inferred equivalent call
						)
					end
					return subscription
				end, function(cause)
					if cause == v or currentTokenError(p2) ~= nil then -- inferred equivalent call
						return Promise.reject(
							verificationError(id, "the local user changed during deletion readback", nil, cause) -- inferred equivalent call
						)
					end

					if typeof(cause) == "table" and cause.responseCode == StatusCodes.NOT_FOUND then
						return nil
					end
					return Promise.reject(verificationError(id, "the deletion readback failed", nil, cause)) -- inferred equivalent call
				end)
			end)
		end)
		return reconcileMutation(p, object)
	end

	local function getPermission(p: number)
		return fetchDeveloperSubscription.getPermission(p, v2)
	end

	local function getPrices(p: number)
		return fetchDeveloperSubscription.getPrices(p, v2)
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
		getSubscriptions = singleEntityResolver.get,
		fetchSubscriptions = singleEntityResolver.fetch,
		getAndFetchSubscriptions = singleEntityResolver.getAndFetch,
		getAccountResetGeneration = singleEntityResolver.getAccountResetGeneration,

		getPermission = getPermission,
		getPrices = getPrices,
		list = list,
		get = get,
		create = create,
		update = update,
		uploadImage = uploadImage,
		activate = activate,
		deactivate = deactivate,
		delete = delete,
		clear = clear,
		dispose = dispose,
	}
end

return createDeveloperSubscriptionStore