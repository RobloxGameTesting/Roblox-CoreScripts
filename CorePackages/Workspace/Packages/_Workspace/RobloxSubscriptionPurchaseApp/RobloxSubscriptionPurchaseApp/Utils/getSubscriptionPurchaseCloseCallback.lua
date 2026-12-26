local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")

local readHasRobloxSubscriptionLua = game:GetEngineFeature("ReadHasRobloxSubscriptionLua")

local enablePromptSignalRobloxSubscriptionPurchaseFinished = game:GetEngineFeature("EnablePromptSignalRobloxSubscriptionPurchaseFinished")

local function getSubscriptionPurchaseCloseCallback()
	local v = false
	if readHasRobloxSubscriptionLua then
		local success, result = pcall(function()
			return Players.LocalPlayer.HasRobloxSubscription
		end)
		v = success and result == true
	end

	if not v and enablePromptSignalRobloxSubscriptionPurchaseFinished then
		return function()
			MarketplaceService:signalPromptRobloxSubscriptionPurchaseFinished(" ", true)
		end
	end

	return nil
end

return getSubscriptionPurchaseCloseCallback