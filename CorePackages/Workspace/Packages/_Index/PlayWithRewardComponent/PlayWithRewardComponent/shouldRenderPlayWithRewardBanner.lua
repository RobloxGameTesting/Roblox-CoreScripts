local Players = game:GetService("Players")

local PlayWithRewardComponent = script:FindFirstAncestor("PlayWithRewardComponent")
local parent = PlayWithRewardComponent.Parent
local PlayWithRewardState = require(parent.PlayWithRewardState)

local function shouldRenderPlayWithRewardBanner(p: string, kind: string, p2: string?, data): boolean
	local localPlayer = Players.LocalPlayer
	local productId = tonumber(data and data.productId or 0) or 0

	return localPlayer ~= nil
		and kind ~= ""
		and p2 ~= nil
		and p2 == p
		and data ~= nil
		and data.adAvailabilityResult == Enum.AdAvailabilityResult.IsAvailable
		and data.experimentVariantData ~= nil
		and (data.experimentVariantData.titleText ~= "" or data.experimentVariantData.subtitleText ~= "")
		and productId ~= 0
end

return shouldRenderPlayWithRewardBanner