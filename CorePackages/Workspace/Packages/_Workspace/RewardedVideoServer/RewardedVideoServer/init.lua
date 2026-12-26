local AdService = game:GetService("AdService")
local Players = game:GetService("Players")

local RewardedVideoAdShowController = require(script.RewardedVideoAdShowController)

local function serverStarterScript()
	local rewardedVideoAdShowController = RewardedVideoAdShowController.new()

	function AdService.OnShowRewardedVideoAd(p, p2)
		return rewardedVideoAdShowController:onShowRewardedVideoAd(p, p2.productId, p2.placementId)
	end

	function AdService.OnRewardedVideoAdResult(p, p2, p3: string, p4: string)
		rewardedVideoAdShowController:onRewardedVideoAdResult(p, p2, p3, p4)
	end

	Players.PlayerRemoving:Connect(function(player)
		rewardedVideoAdShowController:onPlayerRemoving(player)
	end)
end

return {
	serverStarterScript = serverStarterScript,
	["jest.config"] = script["jest.config"],
}