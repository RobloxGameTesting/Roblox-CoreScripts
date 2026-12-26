local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")

local FFlagFlyoutTradesEntryExposureLogging = require(FlyoutSidePanel.Flags.FFlagFlyoutTradesEntryExposureLogging)
local FStringFlyoutTradesEntryIxpLayer = require(FlyoutSidePanel.Flags.FStringFlyoutTradesEntryIxpLayer)

local function logFlyoutTradesEntryExposure(p)
	if not FFlagFlyoutTradesEntryExposureLogging then
		return
	end

	local FStringFlyoutTradesEntryIxpLayer2 = FStringFlyoutTradesEntryIxpLayer
	if FStringFlyoutTradesEntryIxpLayer2 == "" then
		return
	end

	local v = p
	if v == nil then
		if not game:GetEngineFeature("EnableLogFlagLinkedUserLayerExposure") then
			return
		end
		v = game:GetService("IXPService")
	end

	assert(v ~= nil, "IXPService is required to log layer exposure")
	local v2 = v
	pcall(function()
		v2:LogFlagLinkedUserLayerExposure(FStringFlyoutTradesEntryIxpLayer2)
	end)
end

return logFlyoutTradesEntryExposure