local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent

local SharedFlags = require(parent.SharedFlags)
local FFlagCTAChangeMorePageFlyoutButtonTextIxpEnabled = SharedFlags.FFlagCTAChangeMorePageFlyoutButtonTextIxpEnabled

local FStringCTAChangeMorePageFlyoutButtonTextIxpLayer = require(FlyoutSidePanel.Flags.FStringCTAChangeMorePageFlyoutButtonTextIxpLayer)

local function logCTAChangeMorePageFlyoutButtonTextExposure(p)
	if not FFlagCTAChangeMorePageFlyoutButtonTextIxpEnabled then
		return
	end

	local FStringCTAChangeMorePageFlyoutButtonTextIxpLayer2 = FStringCTAChangeMorePageFlyoutButtonTextIxpLayer
	if FStringCTAChangeMorePageFlyoutButtonTextIxpLayer2 == "" then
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
		v2:LogFlagLinkedUserLayerExposure(FStringCTAChangeMorePageFlyoutButtonTextIxpLayer2)
	end)
end

return logCTAChangeMorePageFlyoutButtonTextExposure