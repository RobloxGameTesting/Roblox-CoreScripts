local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local HttpService = game:GetService("HttpService")
local ContentProvider = game:GetService("ContentProvider")
local MarketplaceService = game:GetService("MarketplaceService")
local InsertService = game:GetService("InsertService")
local Players = game:GetService("Players")
local CreatorStoreService = game:GetService("CreatorStoreService")

local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local UrlBuilder = PurchasePromptDeps.UrlBuilder.UrlBuilder

local Promise = require(PurchasePrompt.Promise)
local types = require(PurchasePrompt.types)
local debugLog = require(PurchasePrompt.Utils.debugLog)
local serializeTable = require(PurchasePrompt.Utils.serializeTable)
local isGenericChallengeResponse = require(PurchasePrompt.Utils.isGenericChallengeResponse)
local isGetPassOwnershipApiEnabled = require(PurchasePrompt.Utils.isGetPassOwnershipApiEnabled)

local enablePlayerOwnsBundleApi = game:GetEngineFeature("EnablePlayerOwnsBundleApi")
local enableDevSubscriptionPurchaseWithRobux = game:GetEngineFeature("EnableDevSubscriptionPurchaseWithRobux")
local GetFFlagEnablePromptPurchaseRequestedV2 = require(PurchasePrompt.Flags.GetFFlagEnablePromptPurchaseRequestedV2)
local GetFFlagEnablePromptPurchaseRequestedV2Take2 = require(PurchasePrompt.Flags.GetFFlagEnablePromptPurchaseRequestedV2Take2)
local GetFFlagEnableCreatorStorePurchasingCutover = require(PurchasePrompt.Flags.GetFFlagEnableCreatorStorePurchasingCutover)
local FFlagEnableUnifiedPurchaseFlowForDevSubs = require(parent.SharedFlags).FFlagEnableUnifiedPurchaseFlowForDevSubs

local FFlagUnifiedPurchaseSupportRefetchingLooksAfterUpsell = require(PurchasePrompt.Flags.FFlagUnifiedPurchaseSupportRefetchingLooksAfterUpsell)
local FFlagEnableRequestLocationTypeForSduiPurchase = require(PurchasePrompt.Flags.FFlagEnableRequestLocationTypeForSduiPurchase)

local SharedFlags = require(parent.SharedFlags)
local FFlagUseGetGamePassOwnershipApi = SharedFlags.FFlagUseGetGamePassOwnershipApi

local FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow = SharedFlags.FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow
local EngineFeatureEnablePurchasePayload = SharedFlags.EngineFeatureEnablePurchasePayload
local FFlagEnableMarketplacePurchaseDeepLinkAttribution = SharedFlags.FFlagEnableMarketplacePurchaseDeepLinkAttribution
local FFlagRefreshPriceOnRetryAfterUpsell = require(PurchasePrompt.Flags.FFlagRefreshPriceOnRetryAfterUpsell)
local FFlagPurchasePromptFetchCartPricingForLooks = SharedFlags.FFlagPurchasePromptFetchCartPricingForLooks
local FFlagLuaAppsEnablePromptVIPServerPurchase = SharedFlags.FFlagLuaAppsEnablePromptVIPServerPurchase
local FFlagPurchasePromptHandleEngineGcsChallenges = require(PurchasePrompt.Flags.FFlagPurchasePromptHandleEngineGcsChallenges)

local withEngineGcsChallengeHandling = if FFlagPurchasePromptHandleEngineGcsChallenges
	then require(PurchasePrompt.Utils.withEngineGcsChallengeHandling)
	else nil

local text = string.gsub(ContentProvider.BaseUrl:lower(), "/m.", "/www.")
text = string.gsub(text, "http:", "https:")

string.gsub(text, "https://www", "https://api")
local text2 = string.gsub(text, "https://www", "https://apis")
local text3 = string.gsub(text, "https://www", "https://games")
local text4 = string.gsub(text, "https://www", "https://abtesting")
local text5 = string.gsub(text, "https://www.", "https://catalog.")
local text6 = string.gsub(text, "https://www.", "https://economy.")
local text7 = string.gsub(text, "https://www", "https://users")

local function request(p, callback, callback2)
	debugLog(function()
		return "Request " .. p.Url .. "\n" .. serializeTable(p)
	end)
	return HttpService:RequestInternal(p):Start(function(p2, p3)
		debugLog(function()
			return "Response " .. p.Url .. "\n" .. serializeTable(p3)
		end)
		if p2 then
			local result
			p2, result = pcall(HttpService.JSONDecode, HttpService, p3.Body)

			if p2 then
				callback(result)
			else
				callback2("Could not parse JSON.")
			end
		else
			callback2(tostring(p3.StatusMessage))
		end
	end)
end

local function getABTestGroup(subjectTargetId, experimentName)
	local value = {
		{
			ExperimentName = experimentName,
			SubjectType = 1,
			SubjectTargetId = subjectTargetId,
		},
	}

	return Promise.new(function(resolve, reject)
		return request({
			Url = text4 .. "v1/get-enrollments",
			Method = "POST",
			Body = HttpService:JSONEncode(value),
			Headers = {
				["Content-Type"] = "application/json",
				Accept = "application/json",
			},
		}, resolve, reject)
	end)
end

local function getProductInfo(a, b)
	return MarketplaceService:GetProductInfoAsync(a, b)
end

local function getSubscriptionProductInfo(player)
	return MarketplaceService:GetSubscriptionProductInfoAsync(player)
end

local function getPlayerOwns(player, gamePassId, infoType)
	if infoType == Enum.InfoType.Asset then
		return MarketplaceService:PlayerOwnsAssetAsync(player, gamePassId)
	elseif enablePlayerOwnsBundleApi and infoType == Enum.InfoType.Bundle then
		return MarketplaceService:PlayerOwnsBundleAsync(player, gamePassId)
	elseif infoType == Enum.InfoType.GamePass then
		if FFlagUseGetGamePassOwnershipApi then
			local success, result = pcall(function()
				return MarketplaceService:GetPassOwnershipAsync(player, gamePassId)
			end)
			if success then
				return typeof(result) == "table" and result.Owned == true
			end

			if isGetPassOwnershipApiEnabled() then
				error(result, 0)
			end
		end
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, gamePassId)
	elseif infoType == Enum.InfoType.Subscription then
		return MarketplaceService:IsPlayerSubscribed(player, gamePassId)
	end

	return false
end

local function performPurchase(player, p, p2, p3, flag, p4, p5, p6, p7, p8, p9, p10)
	local v = if FFlagEnableMarketplacePurchaseDeepLinkAttribution or FFlagPurchasePromptHandleEngineGcsChallenges
		then p10
		else nil
	local success, result = pcall(function()
		if GetFFlagEnablePromptPurchaseRequestedV2() or GetFFlagEnablePromptPurchaseRequestedV2Take2() then
			if FFlagAXSupportRentalPurchaseInUnifiedProductPurchaseFlow then
				return MarketplaceService:PerformPurchase(
					player,
					p,
					p2,
					p3,
					flag,
					p4,
					p5,
					p6,
					p7,
					p8,
					if EngineFeatureEnablePurchasePayload then p9 else nil,
					p10
				)
			end
			if EngineFeatureEnablePurchasePayload then
				return MarketplaceService:PerformPurchase(
					player,
					p,
					p2,
					p3,
					flag,
					p4,
					p5,
					p6,
					p7,
					nil,
					p9,
					v
				)
			end
			return MarketplaceService:PerformPurchase(
				player,
				p,
				p2,
				p3,
				flag,
				p4,
				p5,
				p6,
				p7,
				nil,
				nil,
				v
			)
		end
		return MarketplaceService:PerformPurchase(
			player,
			p,
			p2,
			p3,
			flag,
			p4,
			p5,
			p6
		)
	end)

	if success then
		return result
	end

	if isGenericChallengeResponse(result) then
		return result
	end

	error(tostring(result))
end

local function performPurchaseV2(
	player,
	p,
	p2,
	p3,
	flag,
	collectibleItemId,
	collectibleProductId,
	idempotencyKey,
	purchaseAuthToken,
	collectibleItemInstanceId,
	purchaseOptions
)
	local success, result = pcall(function()
		local v = {
			CollectibleItemId = collectibleItemId,
			CollectibleProductId = collectibleProductId,
			IdempotencyKey = idempotencyKey,
			PurchaseAuthToken = purchaseAuthToken,
			CollectibleItemInstanceId = collectibleItemInstanceId,
			PurchaseOptions = purchaseOptions,
		}
		return MarketplaceService:PerformPurchaseV2(
			player,
			p,
			p2,
			p3,
			flag,
			v
		)
	end)

	if success then
		return result
	end

	if isGenericChallengeResponse(result) then
		return result
	end

	error(tostring(result))
end

local function performPurchaseWithGcs(
	player,
	p: number,
	p2: number,
	p3: string,
	flag: boolean,
	p4: string?,
	p5: string?,
	p6: string?,
	p7: string?,
	p8: number?,
	p9: string?,
	p10
)
	return withEngineGcsChallengeHandling(p10, function(p11)
		return performPurchase(
			player,
			p,
			p2,
			p3,
			flag,
			p4,
			p5,
			p6,
			p7,
			p8,
			p9,
			p11
		)
	end)
end

local function performPurchaseV2WithGcs(
	player,
	p: number,
	p2: number,
	p3: string,
	flag: boolean,
	collectibleItemId: string?,
	collectibleProductId: string?,
	idempotencyKey: string?,
	purchaseAuthToken: string?,
	collectibleItemInstanceId: string?,
	p4
)
	return withEngineGcsChallengeHandling(p4, function(purchaseOptions)
		return performPurchaseV2(
			player,
			p,
			p2,
			p3,
			flag,
			collectibleItemId,
			collectibleProductId,
			idempotencyKey,
			purchaseAuthToken,
			collectibleItemInstanceId,
			purchaseOptions
		)
	end)
end

local function performCreatorStorePurchase(a, b)
	local success, result = pcall(function()
		return CreatorStoreService:PerformCreatorStorePurchase(a, b)
	end)

	if success then
		return result
	end

	if isGenericChallengeResponse(result) then
		return result
	end

	error(tostring(result))
end

local function getAssetInfo(p: number)
	return CreatorStoreService:GetAssetInfoAsync(p)
end

local function getCreatorStoreProductInfo(p: number, p2: string)
	return CreatorStoreService:GetCreatorStoreProductInfoAsync(p, p2)
end

local function loadAssetForEquip(p)
	return InsertService:LoadAsset(p)
end

local function getAccountInfo()
	return Promise.new(function(resolve, reject)
		request({
			Url = text7 .. "v1/users/authenticated/app-launch-info",
			Method = "GET",
		}, resolve, reject)
	end)
end

local function getBalanceInfo()
	return Promise.new(function(resolve, reject)
		request({
			Url = text6 .. "v1/user/currency",
			Method = "GET",
		}, resolve, reject)
	end)
end

local function getBundleDetails(p)
	local v = {
		Url = text5 .. "v1/bundles/" .. tostring(p) .. "/details",
		Method = "GET",
	}

	return Promise.new(function(resolve, reject)
		spawn(function()
			request(v, resolve, reject)
		end)
	end)
end

local function getProductPurchasableDetails(player)
	local v = {
		Url = text6 .. "v1/products/" .. tostring(player) .. "?showPurchasable=true",
		Method = "GET",
	}

	return Promise.new(function(resolve, reject)
		spawn(function()
			request(v, resolve, reject)
		end)
	end)
end

local function getCatalogItemDetails(p: number, p2: string)
	local v = {
		Url = string.format("%sv1/catalog/items/%d/details?itemType=%s", text5, p, p2),
		Method = "GET",
	}

	return Promise.new(function(resolve, reject)
		spawn(function()
			request(v, resolve, reject)
		end)
	end)
end

local function getResellers(p: string, value: number?)
	local v = {
		Url = string.format(
			"%smarketplace-sales/v1/item/%s/resellers?cursor=&limit=%d",
			text2,
			p,
			value or 10
		),
		Method = "GET",
	}

	return Promise.new(function(resolve, reject)
		spawn(function()
			request(v, resolve, reject)
		end)
	end)
end

local function postCartPricing(value)
	local v = {
		Url = text2 .. "marketplace-sales/v1/cart-pricing",
		Method = "POST",
		Body = HttpService:JSONEncode(value),
		Headers = {
			["Content-Type"] = "application/json",
			Accept = "application/json",
		},
	}

	return Promise.new(function(resolve, reject)
		spawn(function()
			request(v, function(p)
				resolve(p)
			end, function(err)
				reject(err)
			end)
		end)
	end)
end

local function postInGameItemCartPricing(value)
	local v = {
		Url = text2 .. "checkout/v1/cart-pricing",
		Method = "POST",
		Body = HttpService:JSONEncode(value),
		Headers = {
			["Content-Type"] = "application/json",
			Accept = "application/json",
		},
	}

	return Promise.new(function(resolve, reject)
		request(v, resolve, reject)
	end)
end

local function getSubscriptionPurchaseInfo(player)
	return MarketplaceService:GetSubscriptionPurchaseInfoAsync(player)
end

local function performSubscriptionPurchase(a, b)
	return MarketplaceService:PerformSubscriptionPurchaseV2(a, b)
end

local function getPurchaseWarning(p: string?, p2: number?, flag: boolean)
	local purchaseWarning = UrlBuilder.economy.purchaseWarning.getPurchaseWarning(p, p2, not flag)
	local v = {
		Url = purchaseWarning,
		Method = "GET",
	}
	return Promise.new(function(resolve, reject)
		spawn(function()
			request(v, resolve, reject)
		end)
	end)
end

local function postPurchaseWarningAcknowledge(acknowledgement)
	local v = {
		Url = UrlBuilder.economy.purchaseWarning.ackPurchaseWarning(),
		Method = "POST",

		Body = HttpService:JSONEncode({ acknowledgement = acknowledgement }),
		Headers = {
			["Content-Type"] = "application/json",
			Accept = "application/json",
		},
	}

	return Promise.new(function(_, _)
		spawn(function()
			return HttpService:RequestInternal(v):Start(function(_, _) end)
		end)
	end)
end

local function checkUserPurchaseSettings()
	local v = {
		Url = UrlBuilder.economy.paymentsGateway.checkUserPurchaseSettings(),
		Method = "POST",

		Body = HttpService:JSONEncode("{}"),
		Headers = {
			["Content-Type"] = "application/json",
			Accept = "application/json",
		},
	}

	return Promise.new(function(resolve, reject)
		spawn(function()
			request(v, resolve, reject)
		end)
	end)
end

local function getVngShopUrl()
	local vngShopUrl = UrlBuilder.economy.vngPayments.getVngShopUrl()

	local v = {
		Url = vngShopUrl,
		Method = "GET",
	}

	return Promise.new(function(resolve, reject)
		spawn(function()
			request(v, resolve, reject)
		end)
	end)
end

local function performDevProductEdpPurchase(p: number, value)
	local url

	if FFlagEnableRequestLocationTypeForSduiPurchase then
		local requestLocationType = value.requestLocationType
		if requestLocationType == nil or requestLocationType == "" then
			url = ("%sdeveloper-products/v1/developer-products/%i/purchase"):format(text2, p)
		else
			url = ("%sdeveloper-products/v1/developer-products/%i/purchase?requestLocationType=%s"):format(
				text2,
				p,
				requestLocationType
			)
		end
	else
		url = ("%sdeveloper-products/v1/developer-products/%i/purchase?requestLocationType=ExperienceDetailPage"):format(
			text2,
			p
		)
	end

	local v = {
		Url = url,
		Method = "POST",
		Body = HttpService:JSONEncode(value),
		Headers = {
			["Content-Type"] = "application/json",
			Accept = "application/json",
		},
	}

	return Promise.new(function(resolve, reject)
		spawn(function()
			request(v, resolve, reject)
		end)
	end)
end

local function getExperienceProductInfo(player)
	local url = ("%sv1/games/games-product-info?universeIds=%s"):format(text3, player)

	local v = {
		Url = url,
		Method = "GET",
	}

	return Promise.new(function(resolve, reject)
		spawn(function()
			request(v, resolve, reject)
		end)
	end)
end

local function getUniversePrivateServerSettings(p: number)
	local url = ("%sprivate-servers-api/universe-private-server-settings?universeId=%d"):format(text2, p)

	local v = {
		Url = url,
		Method = "GET",
	}

	return Promise.new(function(resolve, reject)
		spawn(function()
			request(v, resolve, reject)
		end)
	end)
end

local function performExperiencePurchase(p: string, value)
	local url = ("%sv1/purchases/products/%s"):format(text6, p)

	local v = {
		Url = url,
		Method = "POST",
		Body = HttpService:JSONEncode(value),
		Headers = {
			["Content-Type"] = "application/json",
			Accept = "application/json",
		},
	}

	return Promise.new(function(resolve, reject)
		spawn(function()
			request(v, resolve, reject)
		end)
	end)
end

local function performVIPServerPurchase(p: number, value)
	local url = ("%sv1/games/vip-servers/%d"):format(text3, p)

	local v = {
		Url = url,
		Method = "POST",
		Body = HttpService:JSONEncode(value),
		Headers = {
			["Content-Type"] = "application/json",
			Accept = "application/json",
		},
	}

	return Promise.new(function(resolve, reject)
		request(v, resolve, reject)
	end)
end

local function patchVIPServer(text: string, value)
	local v = {
		Url = ("%sv1/vip-servers/%s"):format(text3, text),
		Method = "PATCH",
		Body = HttpService:JSONEncode(value),
		Headers = {
			["Content-Type"] = "application/json",
			Accept = "application/json",
		},
	}

	return Promise.new(function(resolve, reject)
		request(v, resolve, reject)
	end)
end

local function updateVIPServer(p: number, value)
	return patchVIPServer(`{p}`, value)
end

local function updateVIPServerPermissions(p: number, value)
	return patchVIPServer(`{p}/permissions`, value)
end

local function searchUsers(p: string)
	local v = {
		Url = ("%sv1/users/search?keyword=%s&limit=10"):format(text7, HttpService:UrlEncode(p)),
		Method = "GET",
	}

	return Promise.new(function(resolve, reject)
		request(v, resolve, reject)
	end)
end

local function performLookPurchase(p: string, value)
	local url = ("%slook-api/v2/looks/%s/purchase"):format(text2, p)

	local v = {
		Url = url,
		Method = "POST",
		Body = HttpService:JSONEncode(value),
		Headers = {
			["Content-Type"] = "application/json",
			Accept = "application/json",
		},
	}

	return Promise.new(function(resolve, reject)
		spawn(function()
			request(v, resolve, reject)
		end)
	end)
end

local function performLookPurchaseBulkPurchase(lookId: string, p: string, lineItems)
	local url = ("%scloud/v2/avatar-marketplace-orders?idempotencyKey.key=%s"):format(text2, p)

	local v = {
		Url = url,
		Method = "POST",
		Body = HttpService:JSONEncode({
			purchasingUser = `users/{Players.LocalPlayer.UserId}`,
			context = {
				productSurface = "MARKETPLACE_UA",
				lookId = lookId,
				lookContext = {
					lookIds = { lookId },
				},
			},
			fulfillmentGroups = {
				{
					strategy = "BEST_EFFORT",
					lineItems = lineItems,
				},
			},
		}),
		Headers = {
			["Content-Type"] = "application/json",
			Accept = "application/json",
		},
	}

	return Promise.new(function(resolve, reject)
		spawn(function()
			request(v, resolve, reject)
		end)
	end)
end

local function performDeveloperSubscriptionRobuxPurchase(p: string, p2: number)
	if enableDevSubscriptionPurchaseWithRobux then
		local success, result = pcall(function()
			MarketplaceService:PerformSubscriptionPurchaseWithRobuxAsync(p, p2)
		end)
		if not success then
			error(result)
		end
		return
	end

	error("Developer subscription Robux purchase requires engine feature to be enabled")
end

local function getUnifiedPurchaseFlowUserEligibility()
	local url = ("%sroblox-subscriptions/v1/metadata"):format(text2)

	local v = {
		Url = url,
		Method = "GET",
	}

	return Promise.new(function(resolve, reject)
		spawn(function()
			request(v, resolve, reject)
		end)
	end)
end

local function GetLookDetailsV2ProductInfo(p: string)
	local url = string.format("%slook-api/v2/looks/%s", text2, p)

	local v = {
		Url = url,
		Method = "GET",
	}

	return Promise.new(function(resolve, reject)
		spawn(function()
			request(v, resolve, reject)
		end)
	end)
end

local Network = {}

function Network.new()
	local self = {
		getABTestGroup = Promise.promisify(getABTestGroup),
		getProductInfo = Promise.promisify(getProductInfo),
		getPlayerOwns = Promise.promisify(getPlayerOwns),
		performPurchase = if FFlagPurchasePromptHandleEngineGcsChallenges
			then performPurchaseWithGcs
			else Promise.promisify(performPurchase),
		performPurchaseV2 = if FFlagPurchasePromptHandleEngineGcsChallenges
			then performPurchaseV2WithGcs
			else Promise.promisify(performPurchaseV2),
		performCreatorStorePurchase = if GetFFlagEnableCreatorStorePurchasingCutover()
			then Promise.promisify(performCreatorStorePurchase)
			else nil,

		loadAssetForEquip = Promise.promisify(loadAssetForEquip),
		getAccountInfo = Promise.promisify(getAccountInfo),
		getAssetInfo = if GetFFlagEnableCreatorStorePurchasingCutover() then Promise.promisify(getAssetInfo) else nil,
		getBalanceInfo = Promise.promisify(getBalanceInfo),
		getBundleDetails = getBundleDetails,
		getProductPurchasableDetails = getProductPurchasableDetails,
		getCatalogItemDetails = if FFlagRefreshPriceOnRetryAfterUpsell then getCatalogItemDetails else nil,
		getResellers = if FFlagRefreshPriceOnRetryAfterUpsell then getResellers else nil,
		getCreatorStoreProductInfo =
			if GetFFlagEnableCreatorStorePurchasingCutover() then Promise.promisify(getCreatorStoreProductInfo) else nil,

		getSubscriptionPurchaseInfo = Promise.promisify(getSubscriptionPurchaseInfo),
		performSubscriptionPurchase = Promise.promisify(performSubscriptionPurchase),
		getPurchaseWarning = Promise.promisify(getPurchaseWarning),
		postPurchaseWarningAcknowledge = Promise.promisify(postPurchaseWarningAcknowledge),
		checkUserPurchaseSettings = Promise.promisify(checkUserPurchaseSettings),
		getVngShopUrl = Promise.promisify(getVngShopUrl),
		performDevProductEdpPurchase = Promise.promisify(performDevProductEdpPurchase),
		getExperienceProductInfo = Promise.promisify(getExperienceProductInfo),
		performExperiencePurchase = Promise.promisify(performExperiencePurchase),
		getUniversePrivateServerSettings = Promise.promisify(getUniversePrivateServerSettings),
		performVIPServerPurchase = if FFlagLuaAppsEnablePromptVIPServerPurchase then performVIPServerPurchase else nil,
		updateVIPServer = if FFlagLuaAppsEnablePromptVIPServerPurchase then updateVIPServer else nil,
		updateVIPServerPermissions =
			if FFlagLuaAppsEnablePromptVIPServerPurchase then updateVIPServerPermissions else nil,

		searchUsers = if FFlagLuaAppsEnablePromptVIPServerPurchase then searchUsers else nil,
		performLookPurchase = Promise.promisify(performLookPurchase),
		getUnifiedPurchaseFlowUserEligibility = Promise.promisify(getUnifiedPurchaseFlowUserEligibility),
		performLookPurchaseBulkPurchase = if FFlagPurchasePromptFetchCartPricingForLooks
			then Promise.promisify(performLookPurchaseBulkPurchase)
			else nil,

		performDeveloperSubscriptionRobuxPurchase = if FFlagEnableUnifiedPurchaseFlowForDevSubs
			then Promise.promisify(performDeveloperSubscriptionRobuxPurchase)
			else nil,

		getSubscriptionProductInfo =
			if FFlagEnableUnifiedPurchaseFlowForDevSubs then Promise.promisify(getSubscriptionProductInfo) else nil,

		GetLookDetailsV2ProductInfo = if FFlagUnifiedPurchaseSupportRefetchingLooksAfterUpsell
			then Promise.promisify(GetLookDetailsV2ProductInfo)
			else nil,

		postCartPricing = postCartPricing,
		postInGameItemCartPricing = postInGameItemCartPricing,
	}

	setmetatable(self, {
		__tostring = function(): string
			return "Service(Network)"
		end,
	})

	return self
end

return Network