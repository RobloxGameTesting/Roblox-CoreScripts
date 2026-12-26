local CorePackages = game:GetService("CorePackages")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local Promise = require(CorePackages.Packages.Promise)
local AvatarEditorService = game:GetService("AvatarEditorService")
local Url = require(CorePackages.Workspace.Packages.Http).Url
local LuauPolyfill = require(CorePackages.Packages.LuauPolyfill)
local AvatarExperienceInspectAndBuy = require(CorePackages.Workspace.Packages.AvatarExperienceInspectAndBuy)

local text = string.format("https://develop.%s", Url.DOMAIN)
local rbxclientfeature = game:DefineFastString("InspectAndBuyFeature", "InspectAndBuy")

local function request(p, flag, resolve, reject) -- 1 equivalent call inferred from this helper
	return HttpService:RequestInternal(p):Start(function(flag2, err)
		if flag2 and err.StatusCode == 200 then
			local success = true

			local v

			if flag and err.Body ~= "null" then
				success, v = pcall(HttpService.JSONDecode, HttpService, err.Body)
			else
				v = err.Body
			end

			if success then
				resolve(v)
			else
				reject("Could not parse JSON.")
			end
		else
			reject(err)
		end
	end)
end

local function createYieldingPromise(p, p2)
	p.Headers = p.Headers or {}
	p.Headers["rbx-client-feature"] = rbxclientfeature
	return Promise.new(function(resolve, reject)
		coroutine.wrap(function()
			request(p, p2, resolve, reject) -- inferred equivalent call
		end)()
	end)
end

local function getPreviewAvatar(assets)
	local v = {
		Url = Url.APIS_URL .. "look-api/v1/looks/purchase-details",
		Method = "POST",

		Body = HttpService:JSONEncode({ assets = assets }),
		Headers = { ["Content-Type"] = "application/json" },
	}
	return createYieldingPromise(v, true)
end

local function getProductInfo(player)
	return Promise.new(function(resolve, reject)
		local success, result = pcall(function()
			return MarketplaceService:GetProductInfoAsync(player)
		end)

		if success then
			resolve(result)
		else
			reject("Failure in getProductInfo: ", tostring(result))
		end
	end)
end

local function getBatchItemDetails(a, b)
	return Promise.new(function(resolve, reject)
		local success, result = pcall(function()
			return AvatarEditorService:GetBatchItemDetailsAsync(a, b)
		end)

		if success then
			resolve(result)
		else
			reject("Failure in batchGetItemDetails: ", tostring(result))
		end
	end)
end

local function getBatchItemDetailsV2(items)
	local v = {
		Url = Url.CATALOG_URL .. "v1/catalog/items/details",
		Method = "POST",

		Body = HttpService:JSONEncode({ items = items }),
		Headers = { ["Content-Type"] = "application/json" },
	}
	return createYieldingPromise(v, true)
end

local function getItemDetails(a, b)
	return Promise.new(function(resolve, reject)
		local success, result = pcall(function()
			return AvatarEditorService:GetItemDetailsAsync(a, b)
		end)

		if success then
			resolve(result)
		else
			reject("Failure in getItemDetails: ", tostring(result))
		end
	end)
end

local function getPlayerName(userId)
	return Promise.new(function(resolve, reject)
		local success, result = pcall(function()
			return Players:GetNameFromUserIdAsync(userId)
		end)

		if success then
			resolve(result)
		else
			reject("Failure in getPlayerName: ", tostring(result))
		end
	end)
end

local function getAssetBundles(p)
	local v = {
		Url = Url.CATALOG_URL .. "v1/assets/" .. tostring(p) .. "/bundles",
		Method = "GET",
	}

	return createYieldingPromise(v, true)
end

local function getHumanoidDescriptionFromCostumeId(humanoid)
	return Promise.new(function(resolve, _)
		spawn(function()
			local humanoidDescription = Players:GetHumanoidDescriptionFromOutfitIdAsync(humanoid)

			if humanoidDescription then
				resolve(humanoidDescription)
			end
		end)
	end)
end

local function getAssetFavoriteCount(p)
	local v = {
		Url = Url.CATALOG_URL .. "v1/favorites/assets/" .. tostring(p) .. "/count",
		Method = "GET",
	}

	return createYieldingPromise(v, false)
end

local function getBundleFavoriteCount(p)
	local v = {
		Url = Url.CATALOG_URL .. "v1/favorites/bundles/" .. tostring(p) .. "/count",
		Method = "GET",
	}

	return createYieldingPromise(v, false)
end

local function getFavoriteForAsset(p)
	local userId = Players.LocalPlayer.UserId
	local url = Url.CATALOG_URL .. "v1/favorites/users/" .. tostring(userId) .. "/assets/" .. tostring(p) .. "/favorite"
	local v = {
		Url = url,
		Method = "GET",
	}

	return createYieldingPromise(v, true)
end

local function getFavoriteForBundle(p)
	local userId = Players.LocalPlayer.UserId
	local url = Url.CATALOG_URL .. "v1/favorites/users/" .. tostring(userId) .. "/bundles/" .. tostring(p)
		.. "/favorite"
	local v = {
		Url = url,
		Method = "GET",
	}

	return createYieldingPromise(v, true)
end

local function createFavoriteForAsset(p)
	local userId = Players.LocalPlayer.UserId
	local url = Url.CATALOG_URL .. "v1/favorites/users/" .. tostring(userId) .. "/assets/" .. tostring(p) .. "/favorite"
	local v = {
		Url = url,
		Method = "POST",
		Body = HttpService:JSONEncode({}),
	}

	return createYieldingPromise(v, true)
end

local function deleteFavoriteForAsset(p)
	local userId = Players.LocalPlayer.UserId
	local url = Url.CATALOG_URL .. "v1/favorites/users/" .. tostring(userId) .. "/assets/" .. tostring(p) .. "/favorite"
	local v = {
		Url = url,
		Method = "DELETE",
	}

	return createYieldingPromise(v, true)
end

local function createFavoriteForBundle(p)
	local userId = Players.LocalPlayer.UserId
	local url = Url.CATALOG_URL .. "v1/favorites/users/" .. tostring(userId) .. "/bundles/" .. tostring(p)
		.. "/favorite"
	local v = {
		Url = url,
		Method = "POST",
		Body = HttpService:JSONEncode({}),
	}

	return createYieldingPromise(v, true)
end

local function deleteFavoriteForBundle(p)
	local userId = Players.LocalPlayer.UserId
	local url = Url.CATALOG_URL .. "v1/favorites/users/" .. tostring(userId) .. "/bundles/" .. tostring(p)
		.. "/favorite"
	local v = {
		Url = url,
		Method = "DELETE",
	}

	return createYieldingPromise(v, true)
end

local function getEconomyProductInfo(player)
	local v = {
		Url = Url.ECONOMY_URL .. "v1/products/" .. tostring(player) .. "?showPurchasable=true",
		Method = "GET",
	}

	return createYieldingPromise(v, true)
end

local function getModelFromUserId(p)
	return Promise.new(function(resolve, reject)
		spawn(function()
			local humanoidModelFromUserIdAsync = Players:CreateHumanoidModelFromUserIdAsync(p)

			if humanoidModelFromUserIdAsync then
				resolve(humanoidModelFromUserIdAsync)
			else
				reject("Failure in getModelFromUserId")
			end
		end)
	end)
end

local function getCollectibleResellableInstances(p, ownerId)
	local queryString = Url:makeQueryString({
		ownerId = tostring(ownerId),
		ownerType = "User",
		cursor = "",
		limit = 500,
	})

	local url = string.format("%smarketplace-sales/v1/item/%s/resellable-instances?%s", Url.APIS_URL, p, queryString)
	local v = {
		Url = url,
		Method = "GET",
	}
	return createYieldingPromise(v, true)
end

local function getVersionInfo(p)
	local url = string.format("%sv1/assets/%s/saved-versions", text, p)
	local v = {
		Url = url,
		Method = "GET",
	}
	return createYieldingPromise(v, true)
end

local function getExperiencePlayability(p)
	local url = string.format("%sv1/games/multiget-playability-status?universeIds=%s", Url.GAME_URL, p)
	local v = {
		Url = url,
		Method = "GET",
	}
	return createYieldingPromise(v, true)
end

local function getExperienceInfo(p)
	local url = string.format("%sv1/games?universeIds=%s", Url.GAME_URL, p)
	local v = {
		Url = url,
		Method = "GET",
	}
	return createYieldingPromise(v, true)
end

local Network = {}

function Network.new()
	local self = {
		getProductInfo = getProductInfo,
		getEconomyProductInfo = getEconomyProductInfo,
		getPlayerName = getPlayerName,
		getAssetBundles = getAssetBundles,
		getHumanoidDescriptionFromCostumeId = getHumanoidDescriptionFromCostumeId,
		getAssetFavoriteCount = getAssetFavoriteCount,
		getBundleFavoriteCount = getBundleFavoriteCount,
		getFavoriteForAsset = getFavoriteForAsset,
		getFavoriteForBundle = getFavoriteForBundle,
		createFavoriteForAsset = createFavoriteForAsset,
		deleteFavoriteForAsset = deleteFavoriteForAsset,
		createFavoriteForBundle = createFavoriteForBundle,
		deleteFavoriteForBundle = deleteFavoriteForBundle,
		getModelFromUserId = getModelFromUserId,
		getCollectibleResellableInstances = getCollectibleResellableInstances,
		getVersionInfo = getVersionInfo,
		getExperiencePlayability = getExperiencePlayability,
		getExperienceInfo = getExperienceInfo,
		getItemDetails = getItemDetails,
		getPreviewAvatar = getPreviewAvatar,
		getBatchItemDetails = getBatchItemDetails,
		getBatchItemDetailsV2 = getBatchItemDetailsV2,
	}

	setmetatable(self, {
		__tostring = function(): string
			return "Service(Network)"
		end,
	})

	return self
end

return Network