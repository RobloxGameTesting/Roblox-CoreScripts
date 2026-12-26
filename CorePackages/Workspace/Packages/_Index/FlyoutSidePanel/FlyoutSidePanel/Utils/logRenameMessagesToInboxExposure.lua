local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")

local FStringRenameMessagesToInboxIxpLayer = require(FlyoutSidePanel.Flags.FStringRenameMessagesToInboxIxpLayer)

local dict = { MorePage = {}, SidePanel = {} }

local function logRenameMessagesToInboxExposure(key: string, key2: string?, p)
	if not key2 or key2 == "" or dict[key][key2] then
		return
	end

	local FStringRenameMessagesToInboxIxpLayer2 = FStringRenameMessagesToInboxIxpLayer
	if FStringRenameMessagesToInboxIxpLayer2 == "" then
		return
	end

	if p == nil and not game:GetEngineFeature("EnableLogFlagLinkedUserLayerExposure") then
		return
	end
	local v = if p == nil then game:GetService("IXPService") else p

	local success = pcall(function()
		v:LogFlagLinkedUserLayerExposure(FStringRenameMessagesToInboxIxpLayer2)
	end)
	if success then
		dict[key][key2] = true
	end
end

return logRenameMessagesToInboxExposure