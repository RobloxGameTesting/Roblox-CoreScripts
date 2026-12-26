local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local SharedFlags = require(parent.SharedFlags)

local ContentProvider = game:GetService("ContentProvider")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local WebViewService = game:GetService("WebViewService")

local PlatformService

pcall(function()
	PlatformService = game:GetService("PlatformService")
end)

local UpsellFlow = require(PurchasePrompt.Enums.UpsellFlow)
local getUpsellFlow = require(PurchasePrompt.NativeUpsell.getUpsellFlow)
local GetFFlagEnablePaymentSessionIdInRobuxPurchase = require(PurchasePrompt.Flags.GetFFlagEnablePaymentSessionIdInRobuxPurchase)

local getEngineFeaturePromptNativePurchaseWithContext = require(PurchasePrompt.Flags.getEngineFeaturePromptNativePurchaseWithContext)
local FFlagEnableBonusJwtInShop = SharedFlags.FFlagEnableBonusJwtInShop

local function getWebBaseUrl() -- 1 equivalent call inferred from this helper
	local baseUrl = ContentProvider.BaseUrl:lower()
	return (string.gsub(baseUrl, "/m%.", "/www."))
end

local function openRobuxPackageWebView(text: string, onWebViewClosed) -- 1 equivalent call inferred from this helper
	local onWindowClosedConnection
	onWindowClosedConnection = WebViewService.OnWindowClosed:Connect(function()
		WebViewService:CloseWindow()
		if onWindowClosedConnection then
			onWindowClosedConnection:Disconnect()
			onWindowClosedConnection = nil
		end
		if onWebViewClosed then
			onWebViewClosed()
		end
	end)
	WebViewService:OpenWindow(text, "", true)
end

local function tryLaunchNativePurchaseWithContext(data, kind: string)
	local purchaseType = data.purchaseType
	local isInApp = data.isInApp
	if purchaseType == nil or isInApp == nil then
		return false
	end

	local MarketplaceService2 = MarketplaceService
	local promptNativePurchaseWithContext = MarketplaceService2.PromptNativePurchaseWithContext
	if typeof(promptNativePurchaseWithContext) ~= "function" then
		return false
	end

	local v = {
		paymentSessionId = if kind ~= "" then kind else nil,
		purchaseType = purchaseType,
		isInApp = isInApp,
	}

	local flag = false
	pcall(function()
		promptNativePurchaseWithContext(MarketplaceService2, data.mobileProductId, v)
		flag = true
		if data.onNativePurchaseLaunched ~= nil then
			data.onNativePurchaseLaunched()
		end
	end)
	return flag
end

local function startPurchase(data, kind: string)
	local mobileProductId = data.mobileProductId
	local productId = data.productId

	local platform = UserInputService:GetPlatform()
	local upsellFlow = getUpsellFlow(platform)

	if upsellFlow == UpsellFlow.Mobile then
		if getEngineFeaturePromptNativePurchaseWithContext() and tryLaunchNativePurchaseWithContext(data, kind) then
			return
		end

		local localPlayer = Players.LocalPlayer
		local nativePurchaseWithLocalPlayer = game:GetEngineFeature("NativePurchaseWithLocalPlayer")
		local promptNativePurchaseWithPaymentSessionId = game:GetEngineFeature("PromptNativePurchaseWithPaymentSessionId")

		pcall(function()
			local promptNativePurchaseWithLocalPlayerWithPaymentSessionId = MarketplaceService.PromptNativePurchaseWithLocalPlayerWithPaymentSessionId
			local promptNativePurchaseWithLocalPlayer = MarketplaceService.PromptNativePurchaseWithLocalPlayer
			local promptNativePurchaseWithPaymentSessionId2 = MarketplaceService.PromptNativePurchaseWithPaymentSessionId
			local promptNativePurchase = MarketplaceService.PromptNativePurchase

			if
				nativePurchaseWithLocalPlayer
				and promptNativePurchaseWithPaymentSessionId
				and typeof(promptNativePurchaseWithLocalPlayerWithPaymentSessionId) == "function"
			then
				promptNativePurchaseWithLocalPlayerWithPaymentSessionId(MarketplaceService, mobileProductId, kind)
			elseif nativePurchaseWithLocalPlayer and typeof(promptNativePurchaseWithLocalPlayer) == "function" then
				promptNativePurchaseWithLocalPlayer(MarketplaceService, mobileProductId)
			elseif
				promptNativePurchaseWithPaymentSessionId
				and typeof(promptNativePurchaseWithPaymentSessionId2) == "function"
			then
				promptNativePurchaseWithPaymentSessionId2(MarketplaceService, localPlayer, mobileProductId, kind)
			elseif typeof(promptNativePurchase) == "function" then
				promptNativePurchase(MarketplaceService, localPlayer, mobileProductId)
			else
				error("MarketplaceService has no PromptNativePurchase APIs bound")
			end

			if data.onNativePurchaseLaunched ~= nil then
				data.onNativePurchaseLaunched()
			end
		end)
	elseif upsellFlow == UpsellFlow.Xbox then
		if PlatformService == nil then
			return
		end
		pcall(function()
			PlatformService:BeginPlatformStorePurchase(mobileProductId)
		end)
	elseif upsellFlow == UpsellFlow.Web then
		if productId == nil then
			return
		end
		local text = ("%supgrades/paymentmethods?ap=%s"):format(getWebBaseUrl(), tostring(productId)) -- inferred equivalent call
		if kind ~= "" then
			text = ("%s&paymentSessionId=%s"):format(text, kind)
		end
		pcall(function()
			openRobuxPackageWebView(text, data.onWebViewClosed) -- inferred equivalent call
		end)
	end
end

local function launchRobuxPackagePurchase(data)
	local paymentSessionId = GetFFlagEnablePaymentSessionIdInRobuxPurchase() and data.paymentSessionId or ""

	if RunService:IsStudio() then
		return nil
	end

	if FFlagEnableBonusJwtInShop then
		local upsellFlow = getUpsellFlow(UserInputService:GetPlatform())
		local flag = upsellFlow ~= UpsellFlow.Mobile and upsellFlow ~= UpsellFlow.Web
		local bonusJwt = data.bonusJwt
		local redeemBonusToken = data.redeemBonusToken
		if not flag and typeof(bonusJwt) == "string" and bonusJwt ~= "" and redeemBonusToken ~= nil then
			local success, result = pcall(function()
				return redeemBonusToken(bonusJwt, game.GameId)
			end)
			if not success then
				return nil
			end
			if typeof(result) ~= "table" or typeof(result.andThen) ~= "function" then
				return nil
			end

			return result:andThen(function(value)
				local value2 = if typeof(value) == "string" then value else ""
				startPurchase(data, value2)
			end)
		end
	end

	startPurchase(data, paymentSessionId)
	return nil
end

return launchRobuxPackagePurchase