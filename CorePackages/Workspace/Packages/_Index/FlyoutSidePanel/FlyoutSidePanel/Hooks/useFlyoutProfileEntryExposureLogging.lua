local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent

local React = require(parent.React)
local useDrawerVisible = require(parent.Drawer).Hooks.useDrawerVisible
local FStringFlyoutProfileEntryIxpLayer = require(FlyoutSidePanel.Flags.FStringFlyoutProfileEntryIxpLayer)

local IXPService = game:GetService("IXPService")

local function useFlyoutProfileEntryExposureLogging(p)
	local drawerVisible = useDrawerVisible()
	React.useEffect(function()
		if drawerVisible then
			(p or IXPService):LogFlagLinkedUserLayerExposure(FStringFlyoutProfileEntryIxpLayer)
		end
	end, { drawerVisible, p })
end

return useFlyoutProfileEntryExposureLogging