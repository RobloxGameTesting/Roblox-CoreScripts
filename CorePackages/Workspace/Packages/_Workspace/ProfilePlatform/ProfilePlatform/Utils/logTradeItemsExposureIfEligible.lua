local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")

local FFlagProfileTradeItemsExposureLogging = require(ProfilePlatform.Flags.FFlagProfileTradeItemsExposureLogging)
local FStringProfileTradeItemsIxpLayer = require(ProfilePlatform.Flags.FStringProfileTradeItemsIxpLayer)

local function logTradeItemsExposureIfEligible(data)
	if not FFlagProfileTradeItemsExposureLogging then
		return
	end

	if tostring(data.profileId) == tostring(data.localUserId) then
		return
	end

	if not data.localHasPaidTradingAccess or not data.otherHasPaidTradingAccess then
		return
	end

	local FStringProfileTradeItemsIxpLayer2 = FStringProfileTradeItemsIxpLayer
	if FStringProfileTradeItemsIxpLayer2 == "" then
		return
	end

	local ixpService = data.ixpService
	if ixpService == nil then
		if not game:GetEngineFeature("EnableLogFlagLinkedUserLayerExposure") then
			return
		end
		ixpService = game:GetService("IXPService")
	end

	assert(ixpService ~= nil, "IXPService is required to log layer exposure")
	local ixpService2 = ixpService
	pcall(function()
		ixpService2:LogFlagLinkedUserLayerExposure(FStringProfileTradeItemsIxpLayer2)
	end)
end

return logTradeItemsExposureIfEligible