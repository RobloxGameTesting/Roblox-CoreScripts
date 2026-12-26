local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)

local creatorApiHttp = require(DataHydration.creatorApiHttp)
local DeveloperProductStoreTypes = require(script.Parent.DeveloperProductStoreTypes)

local function collectionUrl(baseUrl: string, p: number): string -- 3 equivalent calls inferred from this helper
	return ("%s/developer-products/v2/universes/%d/developer-products"):format(baseUrl, p)
end

local function listUrl(baseUrl: string, p: number): string -- 1 equivalent call inferred from this helper
	return ("%s/creator"):format(collectionUrl(baseUrl, p))
end

local function getUrl(baseUrl: string, p: number, p2: number): string -- 1 equivalent call inferred from this helper
	return ("%s/%d/creator"):format(collectionUrl(baseUrl, p), p2) -- inferred equivalent call
end

local function productUrl(baseUrl: string, p: number, productId: number): string -- 2 equivalent calls inferred from this helper
	return ("%s/%d"):format(collectionUrl(baseUrl, p), productId) -- inferred equivalent call
end

local function requestParts(data)
	local parts = {}
	if data.name ~= nil then
		table.insert(parts, { name = "name", value = data.name })
	end
	if data.description ~= nil then
		table.insert(parts, { name = "description", value = data.description })
	end
	if data.priceInRobux ~= nil then
		table.insert(parts, { name = "price", value = tostring(data.priceInRobux) })
	end
	if data.isForSale ~= nil then
		table.insert(parts, { name = "isForSale", value = tostring(data.isForSale) })
	end
	if data.isManagedPricingEnabled ~= nil then
		table.insert(parts, { name = "isManagedPricingEnabled", value = tostring(data.isManagedPricingEnabled) })
	end
	if data.imageFile ~= nil then
		table.insert(parts, {
			name = "imageFile",
			value = data.imageFile.content,
			fileName = data.imageFile.fileName,
			contentType = data.imageFile.contentType,
		})
	end
	return parts
end

local jsonDecoder = creatorApiHttp.jsonDecoder(function(p)
	return p
end)

local function synthesizedDecoder(callback)
	return creatorApiHttp.jsonDecoder(function(_)
		return callback()
	end)
end

local FetchDeveloperProduct = {}

local function listPage(p: number, pageToken: string?, p2)
	local baseUrl = creatorApiHttp.baseUrl(p2)
	local result = listUrl(baseUrl, p) -- inferred equivalent call

	result = creatorApiHttp.withQuery(result, { pageToken = pageToken })
	return creatorApiHttp.get(p2, result, "developer-product.list", function(p)
		return p
	end)
end

function FetchDeveloperProduct.list(p: number, p2)
	local developerProducts = {}

	local function fetchNext(pageToken: string?, depth: number)
		return listPage(p, pageToken, p2):andThen(function(p)
			for _, developerProduct in p.developerProducts do
				table.insert(developerProducts, developerProduct)
			end

			local nextPageToken = p.nextPageToken
			if nextPageToken ~= nil and nextPageToken ~= "" and depth < 50 then
				return fetchNext(nextPageToken, depth + 1)
			end

			return {
				developerProducts = developerProducts,
				nextPageToken = if depth >= 50 then nextPageToken else nil,
			}
		end)
	end

	return fetchNext(nil, 1)
end

function FetchDeveloperProduct.get(p: number, p2: number, p3)
	return creatorApiHttp.get(
		p3,
		getUrl(creatorApiHttp.baseUrl(p3), p, p2), -- inferred equivalent call
		"developer-product.get",
		function(p)
			return p
		end
	)
end

function FetchDeveloperProduct.create(p: number, options, p2)
	local baseUrl = creatorApiHttp.baseUrl(p2)

	local isForSale = options.isForSale ~= nil and options.isForSale
	local parts = requestParts({
		name = options.name,
		description = options.description,
		priceInRobux = options.priceInRobux,
		isForSale = isForSale,
		isManagedPricingEnabled = options.isManagedPricingEnabled,
		imageFile = options.imageFile,
	})
	return creatorApiHttp.multipart(
		creatorApiHttp.mutatingNetwork(p2),
		"POST",
		collectionUrl(baseUrl, p), -- inferred equivalent call
		parts,
		"developer-product.create",
		jsonDecoder
	)
end

function FetchDeveloperProduct.update(p: number, productId: number, data, p2)
	local baseUrl = creatorApiHttp.baseUrl(p2)
	local parts = requestParts({
		name = data.name,
		description = data.description,
		priceInRobux = data.priceInRobux,
		isForSale = data.isForSale,
		isManagedPricingEnabled = data.isManagedPricingEnabled,
		imageFile = nil,
	})
	return creatorApiHttp.multipart(
		creatorApiHttp.mutatingNetwork(p2),
		"PATCH",
		productUrl(baseUrl, p, productId), -- inferred equivalent call
		parts,
		"developer-product.update",
		synthesizedDecoder(function()
			return {
				productId = productId,
				name = data.name,
				description = data.description,
				isForSale = data.isForSale,
				isManagedPricingEnabled = data.isManagedPricingEnabled,
				priceInformation = if data.priceInRobux ~= nil then { defaultPriceInRobux = data.priceInRobux } else nil,
			}
		end)
	)
end

function FetchDeveloperProduct.setForSale(p: number, productId: number, isForSale: boolean, p2)
	local baseUrl = creatorApiHttp.baseUrl(p2)
	return creatorApiHttp.multipart(
		creatorApiHttp.mutatingNetwork(p2),
		"PATCH",
		productUrl(baseUrl, p, productId), -- inferred equivalent call
		{ { name = "isForSale", value = tostring(isForSale) } },
		"developer-product.set-for-sale",
		synthesizedDecoder(function()
			return { productId = productId, isForSale = isForSale }
		end)
	)
end

function FetchDeveloperProduct.activate(p: number, productId: number, p2)
	return FetchDeveloperProduct.setForSale(p, productId, true, p2)
end

function FetchDeveloperProduct.deactivate(p: number, productId: number, p2)
	return FetchDeveloperProduct.setForSale(p, productId, false, p2)
end

return FetchDeveloperProduct