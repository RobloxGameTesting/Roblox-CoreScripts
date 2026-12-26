local Package = script.Parent.Parent
local Players = game:GetService("Players")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local MarketplaceService = game:GetService("MarketplaceService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local getPaymentPlatform = require(Package.Utils.getPaymentPlatform)

local GetFFlagEnableLuobuInGameUpsell = require(Package.Flags.GetFFlagEnableLuobuInGameUpsell)
local GetFFlagUsePlatformNameForUnknown = require(Package.Flags.GetFFlagUsePlatformNameForUnknown)
local GetFFlagEnableQuestIAPAnalytics = require(Package.Flags.GetFFlagEnableQuestIAPAnalytics)

local Analytics = {}

function Analytics.new()
	local self = {}

	setmetatable(self, {
		__tostring = function(): string
			return "Service(Analytics)"
		end,
	})

	local function GetPlatformString()
		local platform = UserInputService:GetPlatform()
		local platformString = "UNKNOWN"
		if GetFFlagUsePlatformNameForUnknown() then
			platformString = tostring(platform)
		end

		if platform == Enum.Platform.Windows then
			platformString = "Windows"
		elseif platform == Enum.Platform.OSX then
			platformString = "OSX"
		elseif platform == Enum.Platform.IOS then
			platformString = "IOS"
		elseif platform == Enum.Platform.Android then
			local userAgent = HttpService:GetUserAgent()
			platformString = string.find(userAgent, "AmazonAppStore") and "Amazon" or "Android"

			if GetFFlagEnableQuestIAPAnalytics() and string.find(userAgent, "OculusQuest3Store") then
				platformString = "Quest"
			end
		elseif platform == Enum.Platform.XBoxOne then
			platformString = "XBoxOne"
		elseif platform == Enum.Platform.UWP then
			platformString = "UWP"
		elseif platform == Enum.Platform.PS4 then
			platformString = "PlayStation"
		end

		if GetFFlagEnableLuobuInGameUpsell() then
			platformString += "-Luobu"
		end

		return platformString
	end

	local function ReportPlatformCounter(text) -- 13 equivalent calls inferred from this helper
		if RunService:IsStudio() then
			return
		end
		RbxAnalyticsService:ReportCounter(text .. GetPlatformString())
	end

	function self.sendCounter(p: string)
		if RunService:IsStudio() then
			return
		end
		RbxAnalyticsService:ReportCounter(p)
	end

	local function ReportEvent(p, options) -- 16 equivalent calls inferred from this helper
		if RunService:IsStudio() then
			return
		end
		RbxAnalyticsService:SetRBXEvent("client", "InGamePrompt", p, options or {})
	end

	function self.signalEvent(p, options)
		ReportEvent(p, options) -- inferred equivalent call
	end

	function self.reportRobuxUpsellStarted()
		return MarketplaceService:ReportRobuxUpsellStarted()
	end

	function self.signalPurchaseSuccess(player, infoType, p, p2)
		if infoType == Enum.InfoType.Product then
			MarketplaceService:SignalClientPurchaseSuccess(p2.receipt, Players.LocalPlayer.UserId, player)
		else
			MarketplaceService:ReportAssetSale(player, p)
		end
	end

	function self.signalAdultLegalTextShown()
		RbxAnalyticsService:SetRBXEvent("client", "InGamePrompt", "AdultLegalTextShown", { gameID = game.GameId })
	end

	function self.signalFailedPurchasePostUpsell()
		ReportPlatformCounter("FailedBalanceCheckPostUpsell") -- inferred equivalent call
	end

	function self.signalProductPurchaseShown(productId, requestType)
		ReportEvent("ProductPurchaseShown", { -- inferred equivalent call
			gameID = game.GameId,
			productId = productId,
			requestType = tostring(requestType),
		})
		ReportPlatformCounter("ProductPurchaseShown") -- inferred equivalent call
	end

	function self.signalProductPurchaseUpsellShown(productId, requestType, iapProductId)
		ReportEvent("ProductPurchaseUpsellShown", { -- inferred equivalent call
			gameID = game.GameId,
			productId = productId,
			requestType = tostring(requestType),
			iapProductId = iapProductId,
		})
		ReportPlatformCounter("ProductPurchaseUpsellShown") -- inferred equivalent call
	end

	function self.signalProductPurchaseConfirmed(productId, requestType)
		ReportEvent("ProductPurchaseConfirmed", { -- inferred equivalent call
			gameID = game.GameId,
			productId = productId,
			requestType = tostring(requestType),
		})
		ReportPlatformCounter("ProductPurchaseConfirmed") -- inferred equivalent call
	end

	function self.signalProductPurchaseUpsellConfirmed(productId, requestType, iapProductId)
		ReportEvent("ProductPurchaseUpsellConfirmed", { -- inferred equivalent call
			gameID = game.GameId,
			productId = productId,
			requestType = tostring(requestType),
			iapProductId = iapProductId,
		})
		ReportPlatformCounter("ProductPurchaseUpsellConfirmed") -- inferred equivalent call
	end

	function self.signalScaryModalShown(productId, requestType, iapProductId)
		ReportEvent("ScaryModalShown", { -- inferred equivalent call
			gameID = game.GameId,
			productId = productId,
			requestType = requestType,
			iapProductId = iapProductId or "",
		})
		ReportPlatformCounter("ScaryModalShown" .. requestType) -- inferred equivalent call
	end

	function self.signalScaryModalConfirmed(productId, requestType, iapProductId)
		ReportEvent("ScaryModalConfirmed", { -- inferred equivalent call
			gameID = game.GameId,
			productId = productId,
			requestType = requestType,
			iapProductId = iapProductId or "",
		})
		ReportPlatformCounter("ScaryModalConfirmed" .. requestType) -- inferred equivalent call
	end

	function self.signalScaryModalCanceled(productId, requestType, iapProductId)
		ReportEvent("ScaryModalCanceled", { -- inferred equivalent call
			gameID = game.GameId,
			productId = productId,
			requestType = requestType,
			iapProductId = iapProductId or "",
		})
		ReportPlatformCounter("ScaryModalCanceled" .. requestType) -- inferred equivalent call
	end

	function self.signalXboxInGamePurchaseCanceled(productId, requestType, iapProductId)
		ReportEvent("XboxPaymentsInGamePurchaseCanceled", { -- inferred equivalent call
			gameID = game.GameId,
			productId = productId,
			requestType = requestType,
			iapProductId = iapProductId or "",
		})
		if not RunService:IsStudio() then
			RbxAnalyticsService:ReportCounter("XboxPaymentsInGamePurchaseCanceled")
		end
	end

	function self.signalXboxInGamePurchaseSuccess(productId, requestType, iapProductId)
		ReportEvent("XboxPaymentsInGamePurchaseSuccess", { -- inferred equivalent call
			gameID = game.GameId,
			productId = productId,
			requestType = requestType,
			iapProductId = iapProductId or "",
		})
		if not RunService:IsStudio() then
			RbxAnalyticsService:ReportCounter("XboxPaymentsInGamePurchaseSuccess")
		end
	end

	function self.signalXboxInGamePurchaseFailure(productId, requestType, iapProductId)
		ReportEvent("XboxPaymentsInGamePurchaseFailure", { -- inferred equivalent call
			gameID = game.GameId,
			productId = productId,
			requestType = requestType,
			iapProductId = iapProductId or "",
		})
		if not RunService:IsStudio() then
			RbxAnalyticsService:ReportCounter("XboxPaymentsInGamePurchaseFailure")
		end
	end

	function self.signalTwoSVSettingsErrorShown(productId, requestType)
		ReportEvent("2SVSettingsErrorShown", { -- inferred equivalent call
			gameID = game.GameId,
			productId = productId,
			requestType = requestType,
		})
		ReportPlatformCounter("2SVSettingsErrorShown") -- inferred equivalent call
	end

	function self.signalTwoSVSettingsErrorConfirmed(productId, requestType)
		ReportEvent("2SVSettingsErrorConfirmed", { -- inferred equivalent call
			gameID = game.GameId,
			productId = productId,
			requestType = requestType,
		})
		ReportPlatformCounter("2SVSettingsErrorConfirmed") -- inferred equivalent call
	end

	function self.signalRobuxUpsellInGameIXP(flag)
		ReportEvent("RobuxUpsellInGameIXP", {}) -- inferred equivalent call
		if flag then
			ReportPlatformCounter("RobuxUpsellInGameIXP") -- inferred equivalent call
		end
	end

	function self.signalAvatarCreationPurchaseSubmit()
		RbxAnalyticsService:SetRBXEvent("client", "InGamePrompt", "AvatarCreationPurchaseSubmit", {
			gameID = game.GameId,
		})
		ReportPlatformCounter("AvatarCreationPurchaseSubmit") -- inferred equivalent call
	end

	function self.signalUserSettingEligibilityModal(requestType)
		ReportEvent("UserSettingEligibilityModalShown", { -- inferred equivalent call
			gameID = game.GameId,
			requestType = requestType,
		})
		ReportPlatformCounter("UserSettingEligibilityModalShown" .. requestType) -- inferred equivalent call
	end

	function self.signalEconomicRestrictionError(violationType, timeoutMinutes)
		ReportEvent("EconomicRestrictionErrorShown", { -- inferred equivalent call
			gameID = game.GameId,
			violationType = violationType,
			timeoutMinutes = timeoutMinutes,
		})
	end

	return self
end

return Analytics