local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local Promise = require(parent.Promise)

local createSingleEntityResolver = require(DataHydration.createSingleEntityResolver)

local fetchDeveloperProduct = require(script.Parent.fetchDeveloperProduct)
local DeveloperProductStoreTypes = require(script.Parent.DeveloperProductStoreTypes)

local function createDeveloperProductStore(options)
	local options2 = options or {}
	local v = { network = options2.network, baseUrl = options2.baseUrl }

	local singleEntityResolver = createSingleEntityResolver(function(p: number)
		return fetchDeveloperProduct.list(p, v)
	end)

	local function list(p: number)
		return fetchDeveloperProduct.list(p, v):andThen(function(p2)
			singleEntityResolver.update(p, p2)
			return p2
		end)
	end

	local function get(a: number, b: number)
		return fetchDeveloperProduct.get(a, b, v)
	end

	local function imageVerificationError(product, p: string) -- 3 equivalent calls inferred from this helper
		return {
			errorMessage = ("Developer product %s was created, but its uploaded image could not be verified because %s. Do not create another product; inspect the existing product before retrying."):format(
				tostring(product.productId),
				p
			),
			product = product,
		}
	end

	local function readBackMutation(p: number, product, iconImageAssetId: number?, flag: boolean?)
		local result = fetchDeveloperProduct.get(p, product.productId, v)
		local v2 = if iconImageAssetId == nil
			then result:catch(function()
				if flag then
					singleEntityResolver.fetch(p)
					return Promise.reject({
						errorMessage = "The developer product update may have saved, but its text could not be verified because the follow-up read failed. List the product before retrying.",

						product = { productId = product.productId },
						outcome = "unverified",
					})
				end

				return product
			end)
			else result:catch(function()
				return Promise.reject(imageVerificationError(product, "the product could not be read back")) -- inferred equivalent call
			end)

		return v2:andThen(function(p2)
			singleEntityResolver.fetch(p)
			if iconImageAssetId ~= nil and p2.iconImageAssetId ~= iconImageAssetId then
				return Promise.reject(imageVerificationError(product, "the stored icon did not match the returned icon")) -- inferred equivalent call
			end
			return p2
		end)
	end

	local function create(p: number, p2)
		return fetchDeveloperProduct.create(p, p2, v):andThen(function(product)
			if p2.imageFile ~= nil and product.iconImageAssetId == nil then
				return Promise.reject(imageVerificationError(product, "the API did not return an image asset ID")) -- inferred equivalent call
			end
			return readBackMutation(
				p,
				product,
				if p2.imageFile ~= nil then product.iconImageAssetId else nil
			)
		end)
	end

	local function update(p: number, p2: number, p3, flag: boolean?)
		return fetchDeveloperProduct.update(p, p2, p3, v)
			:andThen(function(product)
				return readBackMutation(p, product, nil, flag)
			end)
	end

	local function activate(p: number, p2: number)
		return fetchDeveloperProduct.activate(p, p2, v):andThen(function(product)
			return readBackMutation(p, product)
		end)
	end

	local function deactivate(p: number, p2: number)
		return fetchDeveloperProduct.deactivate(p, p2, v)
			:andThen(function(product)
				return readBackMutation(p, product)
			end)
	end

	local function clear()
		singleEntityResolver.clear()
	end

	local function dispose()
		singleEntityResolver.dispose()
	end

	return {
		getProducts = singleEntityResolver.get,
		fetchProducts = singleEntityResolver.fetch,
		getAndFetchProducts = singleEntityResolver.getAndFetch,
		getAccountResetGeneration = singleEntityResolver.getAccountResetGeneration,

		list = list,
		get = get,
		create = create,
		update = update,
		activate = activate,
		deactivate = deactivate,
		clear = clear,
		dispose = dispose,
	}
end

return createDeveloperProductStore