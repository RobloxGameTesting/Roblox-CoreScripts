local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Promise = require(parent.Promise)
local creatorApiHttp = require(DataHydration.creatorApiHttp)
local DeveloperSubscriptionTypes = require(script.Parent.DeveloperSubscriptionTypes)

local function collectionUrl(baseUrl: string, p: number): string -- 3 equivalent calls inferred from this helper
	return ("%s/experience-subscriptions/v1/experiences/%d/experience-subscriptions"):format(baseUrl, p)
end

local function subscriptionUrl(baseUrl: string, p: number, id: string): string -- 3 equivalent calls inferred from this helper
	return ("%s/%s"):format(collectionUrl(baseUrl, p), id) -- inferred equivalent call
end

local function normalize(p) -- 3 equivalent calls inferred from this helper
	local clone = table.clone(p)

	if clone.productType == nil and clone.developerSubscriptionProductType ~= nil then
		clone.productType = clone.developerSubscriptionProductType
		clone.developerSubscriptionProductType = nil
	end
	assert(typeof(clone.id) == "string" and clone.id ~= "", "Invalid Developer Subscription ID")
	return clone
end

local function successDecoder(callback) -- 4 equivalent calls inferred from this helper
	local jsonDecoder = creatorApiHttp.jsonDecoder(function(p)
		return p
	end)
	return function(p)
		local v, v2, v3 = jsonDecoder(p)
		if v2 ~= nil then
			return nil, v2, v3
		end

		assert(typeof(v.success) == "boolean", "Invalid Developer Subscription mutation success")
		return {
			success = v.success,
			responseCode = p.statusCode,
			failureReason = v.failureReason,
			subscription = if v.success then callback() else nil,
		}, nil, nil
	end
end

local function imageSuccessDecoder(id: string) -- 1 equivalent call inferred from this helper
	local jsonDecoder = creatorApiHttp.jsonDecoder(function(p)
		return p
	end)
	return function(p)
		local v, v2, v3 = jsonDecoder(p)
		if v2 ~= nil then
			return nil, v2, v3
		end
		assert(typeof(v) == "table", "Invalid Developer Subscription image upload response")

		assert(typeof(v.status) == "boolean", "Invalid Developer Subscription image upload status")
		return {
			success = v.status,
			responseCode = p.statusCode,
			subscription = if v.status then { id = id } else nil,
		}, nil, nil
	end
end

local function fn(p)
	local v, v2, v3 = creatorApiHttp.jsonDecoder(function(p)
		return p
	end)(p)
	if v2 ~= nil then
		return nil, v2, v3
	end

	if v.success == false then
		return {
			success = false,
			responseCode = p.statusCode,
			failureReason = v.failureReason,
		}, nil, nil
	end

	return {
		success = true,
		responseCode = p.statusCode,
		subscription = normalize(v.developerSubscription), -- inferred equivalent call
	}, nil, nil
end

local FetchDeveloperSubscription = {}

function FetchDeveloperSubscription.getPermission(p: number, p2)
	return creatorApiHttp.get(
		p2,
		("%s/permission"):format(collectionUrl(creatorApiHttp.baseUrl(p2), p)),
		"developer-subscription.permission",
		function(p)
			return { canEdit = p.canUserEditExperienceSubscription == true }
		end
	)
end

function FetchDeveloperSubscription.getPrices(p: number, p2)
	return creatorApiHttp.get(
		p2,
		("%s/prices"):format(collectionUrl(creatorApiHttp.baseUrl(p2), p)),
		"developer-subscription.prices",
		function(p)
			return { priceTierPrices = p.priceTierPrices or {} }
		end
	)
end

local function listPage(universeId: number, cursor: string?, p)
	local result = creatorApiHttp.withQuery(
		collectionUrl(creatorApiHttp.baseUrl(p), universeId), -- inferred equivalent call
		{ cursor = cursor, resultsPerPage = "50" }
	)
	return creatorApiHttp.get(p, result, "developer-subscription.list", function(data)
		return {
			developerSubscriptions = data.developerSubscriptions or {},
			nextCursor = data.nextCursor,
			hasMoreResults = data.hasMoreResults == true,
		}
	end)
end

function FetchDeveloperSubscription.list(universeId: number, p)
	local developerSubscriptions = {}
	local nextCursorSet = {}
	local idSet = {}

	local function fetchNext(cursor: string?, depth: number)
		return listPage(universeId, cursor, p):andThen(function(data)
			for _, developerSubscription in data.developerSubscriptions do
				local clone = normalize(developerSubscription) -- inferred equivalent call
				assert(
					clone.universeId == nil or clone.universeId == universeId,
					"Developer Subscription list contains an item from another universe"
				)

				assert(not idSet[clone.id], "Developer Subscription list contains a duplicate ID")
				idSet[clone.id] = true
				table.insert(developerSubscriptions, clone)
			end

			local nextCursor = data.nextCursor
			local hasMoreResults = data.hasMoreResults
			if hasMoreResults then
				if nextCursor == nil or nextCursor == "" then
					return Promise.reject({
						code = "IncompleteDeveloperSubscriptionList",
						message = "The service reported another page without a cursor",
						developerSubscriptions = developerSubscriptions,
					})
				end
				if nextCursorSet[nextCursor] or depth >= 50 then
					return Promise.reject({
						code = "IncompleteDeveloperSubscriptionList",
						message = nextCursorSet[nextCursor] and "Repeated cursor" or "Page limit reached",
						developerSubscriptions = developerSubscriptions,
						nextCursor = nextCursor,
					})
				end
				nextCursorSet[nextCursor] = true
				return fetchNext(nextCursor, depth + 1)
			end

			return { developerSubscriptions = developerSubscriptions }
		end)
	end

	return fetchNext(nil, 1)
end

function FetchDeveloperSubscription.get(universeId: number, id: string, p)
	return creatorApiHttp.get(
		p,
		subscriptionUrl(creatorApiHttp.baseUrl(p), universeId, id), -- inferred equivalent call
		"developer-subscription.get",
		function(p)
			local clone = normalize(p) -- inferred equivalent call
			assert(clone.id == id, "Developer Subscription response ID does not match the requested ID")

			assert(
				clone.universeId == nil or clone.universeId == universeId,
				"Developer Subscription response universe does not match the requested universe"
			)

			return clone
		end
	)
end

function FetchDeveloperSubscription.create(p: number, options, p2)
	return creatorApiHttp.json(
		creatorApiHttp.mutatingNetwork(p2),
		"POST",
		collectionUrl(creatorApiHttp.baseUrl(p2), p), -- inferred equivalent call
		{
			productName = options.name,
			productDescription = options.description,
			productType = options.productType,
			basePriceId = options.basePriceId,
			currencyType = options.currencyType,
			priceInRobux = options.priceInRobux,
			isRegionalPricingEnabled = options.isRegionalPricingEnabled,
		},
		"developer-subscription.create",
		fn
	)
end

function FetchDeveloperSubscription.update(p: number, id: string, data, p2)
	return creatorApiHttp.json(
		creatorApiHttp.mutatingNetwork(p2),
		"PATCH",
		subscriptionUrl(creatorApiHttp.baseUrl(p2), p, id), -- inferred equivalent call
		{
			description = data.description,
			basePriceId = data.basePriceId,
			currencyType = data.currencyType,
			priceInRobux = data.priceInRobux,
			isRegionalPricingEnabled = data.isRegionalPricingEnabled,
		},
		"developer-subscription.update",
		successDecoder(function() -- inferred equivalent call
			return {
				id = id,
				description = data.description,
				basePriceId = data.basePriceId,
				priceInRobux = data.priceInRobux,
			}
		end)
	)
end

function FetchDeveloperSubscription.uploadImage(p: number, id: string, value: number, p2, p3)
	return creatorApiHttp.multipart(
		creatorApiHttp.mutatingNetwork(p3),
		"POST",
		("%s/upload-image"):format(subscriptionUrl(creatorApiHttp.baseUrl(p3), p, id)),
		{ { name = "ActingUserId", value = tostring(value) }, creatorApiHttp.imagePart(p2) },
		"developer-subscription.upload-image",
		imageSuccessDecoder(id) -- inferred equivalent call
	)
end

function FetchDeveloperSubscription.activate(p: number, id: string, p2)
	return creatorApiHttp.json(
		creatorApiHttp.mutatingNetwork(p2),
		"POST",
		("%s/activate"):format(subscriptionUrl(creatorApiHttp.baseUrl(p2), p, id)),
		nil,
		"developer-subscription.activate",
		successDecoder(function() -- inferred equivalent call
			return { id = id }
		end)
	)
end

function FetchDeveloperSubscription.deactivate(p: number, id: string, cancelRenewals: boolean, p2)
	local result = creatorApiHttp.withQuery(
		("%s/deactivate"):format(subscriptionUrl(creatorApiHttp.baseUrl(p2), p, id)),
		{ cancelRenewals = tostring(cancelRenewals) }
	)
	return creatorApiHttp.json(
		creatorApiHttp.mutatingNetwork(p2),
		"POST",
		result,
		nil,
		"developer-subscription.deactivate",
		successDecoder(function() -- inferred equivalent call
			return { id = id }
		end)
	)
end

function FetchDeveloperSubscription.delete(p: number, id: string, p2)
	return creatorApiHttp.json(
		creatorApiHttp.mutatingNetwork(p2),
		"DELETE",
		subscriptionUrl(creatorApiHttp.baseUrl(p2), p, id), -- inferred equivalent call
		nil,
		"developer-subscription.delete",
		successDecoder(function() -- inferred equivalent call
			return { id = id }
		end)
	)
end

return FetchDeveloperSubscription