local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent

local React = require(parent.React)
local useDrawerVisible = require(parent.Drawer).Hooks.useDrawerVisible
local logCTAChangeMorePageFlyoutButtonTextExposure = require(FlyoutSidePanel.Utils.logCTAChangeMorePageFlyoutButtonTextExposure)

local function useCTAChangeMorePageFlyoutButtonTextExposureLogging()
	local drawerVisible = useDrawerVisible()
	React.useEffect(function()
		if drawerVisible then
			logCTAChangeMorePageFlyoutButtonTextExposure()
		end
	end, { drawerVisible })
end

return useCTAChangeMorePageFlyoutButtonTextExposureLogging