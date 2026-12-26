local IXPService = game:GetService("IXPService")

local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent

local React = require(parent.React)
local useDrawerVisible = require(parent.Drawer).Hooks.useDrawerVisible

local defineFastString = game:DefineFastString("FlyoutSidePanelIxpLayer", "Universality.MorePage.Exposure")

local function useFlyoutSidePanelExposureLogging(p)
	local drawerVisible = useDrawerVisible()
	React.useEffect(function()
		if drawerVisible and defineFastString ~= "" then
			local v = if p == nil then IXPService else p
			v:LogFlagLinkedUserLayerExposure(defineFastString)
		end
	end, { drawerVisible, p })
end

return useFlyoutSidePanelExposureLogging