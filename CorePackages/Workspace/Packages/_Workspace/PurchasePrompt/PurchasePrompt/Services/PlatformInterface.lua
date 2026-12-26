local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local Base64 = require(PurchasePrompt.Utils.Base64)
local PurchaseFlow = require(PurchasePrompt.Enums.PurchaseFlow)
local Constants = require(PurchasePrompt.Misc.Constants)
local MarketplaceService = game:GetService("MarketplaceService")
local BrowserService = game:GetService("BrowserService")
local HttpService = game:GetService("HttpService")
local PlatformService

pcall(function()
	PlatformService = game:GetService("PlatformService")
end)

local SharedFlags = require(parent.SharedFlags)
local GetFStringVNGWebshopUrl = SharedFlags.GetFStringVNGWebshopUrl
local function isInExperienceBuyRobuxRoutingEnabled() -- 4 equivalent calls inferred from this helper
	return SharedFlags.FFlagEnableBuyRobuxNewRouting and SharedFlags.FFlagEnableBuyRobuxNewRoutingInExperience
end

local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local UrlBuilder = PurchasePromptDeps.UrlBuilder.UrlBuilder

local text = string.gsub(ContentProvider.BaseUrl:lower(), "/m.", "/www.")

local PlatformInterface = {}

local function addContextToUrl(text: string, items)
	for k, item in items do
		if item then
			if text:find("?") then
				text ..= ("&%s=%s"):format(k, item)
			else
				text ..= ("?%s=%s"):format(k, item)
			end
		end
	end
	return text
end

function PlatformInterface.new()
	local self = {}

	setmetatable(self, {
		__tostring = function(): string
			return "Service(PlatformInterface)"
		end,
	})

	function self.startRobuxUpsellWebByFlow(p, productId: string)
		if p == PurchaseFlow.RobuxUpsellV2 or p == PurchaseFlow.LargeRobuxUpsell then
			GuiService:OpenBrowserWindow(("%supgrades/paymentmethods?ap=%s"):format(text, productId))
		elseif isInExperienceBuyRobuxRoutingEnabled() then -- inferred equivalent call
			local BuyRobuxInExperience = require(parent.BuyRobuxInExperience)
			BuyRobuxInExperience.openBuyRobux({ productId = productId }, function(p: string)
				GuiService:OpenBrowserWindow(p)
			end, "PurchasePrompt.startRobuxUpsellWebByFlow")
		else
			GuiService:OpenBrowserWindow(("%sUpgrades/Robux.aspx?product_id=%s"):format(text, productId))
		end
	end

	function self.startRobuxUpsellWebByFlowWithContext(items, p, productId: string)
		local isRobuxUpsellV2 = p == PurchaseFlow.RobuxUpsellV2 or p == PurchaseFlow.LargeRobuxUpsell
		if isInExperienceBuyRobuxRoutingEnabled() and not isRobuxUpsellV2 then -- inferred equivalent call
			local BuyRobuxInExperience = require(parent.BuyRobuxInExperience)
			BuyRobuxInExperience.openBuyRobux({
				productId = productId,
				analyticId = items.analyticId,
			}, function(p: string)
				GuiService:OpenBrowserWindow(p)
			end, "PurchasePrompt.startRobuxUpsellWebByFlowWithContext")
			return
		end

		local text2
		if isRobuxUpsellV2 then
			text2 = ("%supgrades/paymentmethods?ap=%s"):format(text, productId)
		else
			text2 = ("%sUpgrades/Robux.aspx?product_id=%s"):format(text, productId)
		end

		local contextToUrl = addContextToUrl(text2, items)
		GuiService:OpenBrowserWindow(contextToUrl)
	end

	function self.openSecuritySettings(p: string?)
		if p then
			local encoded = Base64.Encode(p)
			local text2 = ("%smy/account?challenge=%s#!/security"):format(text, encoded)
			GuiService:OpenBrowserWindow(text2)
		else
			local text2 = ("%smy/account#!/security"):format(text)
			GuiService:OpenBrowserWindow(text2)
		end
	end

	function self.openTermsOfUse()
		local terms = UrlBuilder.static.about.terms()

		GuiService:OpenBrowserWindow(terms)
	end

	function self.openTermsOfUseDMCCA()
		local json = HttpService:JSONEncode({
			command = "open",
			url = Constants.TermsOfUse.DMCCAUrl,
		})
		BrowserService:SendCommand(json)
	end

	function self.openRobuxStore()
		if isInExperienceBuyRobuxRoutingEnabled() then -- inferred equivalent call
			local BuyRobuxInExperience = require(parent.BuyRobuxInExperience)
			BuyRobuxInExperience.openBuyRobux({}, function(p: string)
				GuiService:OpenBrowserWindow(p)
			end, "PurchasePrompt.openRobuxStore")
		else
			GuiService:OpenBrowserWindow(("%sUpgrades/Robux.aspx"):format(text))
		end
	end

	function self.openRobuxStoreWithContext(items, productId: string?)
		if isInExperienceBuyRobuxRoutingEnabled() then -- inferred equivalent call
			local BuyRobuxInExperience = require(parent.BuyRobuxInExperience)
			BuyRobuxInExperience.openBuyRobux({
				productId = productId,
				analyticId = items.analyticId,
			}, function(p: string)
				GuiService:OpenBrowserWindow(p)
			end, "PurchasePrompt.openRobuxStoreWithContext")
			return
		end

		local text2 = ("%sUpgrades/Robux.aspx"):format(text)
		if productId then
			text2 ..= ("?product_id=%s"):format(productId)
		end
		text2 = addContextToUrl(text2, items)
		GuiService:OpenBrowserWindow(text2)
	end

	function self.openPaymentsPageWithContext(items, p: string)
		local text2 = ("%supgrades/paymentmethods?ap=%s"):format(text, p)
		text2 = addContextToUrl(text2, items)
		GuiService:OpenBrowserWindow(text2)
	end

	function self.promptNativePurchaseWithLocalPlayer(player)
		return MarketplaceService:PromptNativePurchaseWithLocalPlayer(player)
	end

	function self.promptNativePurchase(a, b)
		return MarketplaceService:PromptNativePurchase(a, b)
	end

	function self.beginPlatformStorePurchase(player)
		return PlatformService:BeginPlatformStorePurchase(player)
	end

	function self.openVngStore(kind: string)
		if not kind or kind == "" then
			kind = GetFStringVNGWebshopUrl()
		end
		GuiService:OpenBrowserWindow(kind)
	end

	return self
end

return PlatformInterface