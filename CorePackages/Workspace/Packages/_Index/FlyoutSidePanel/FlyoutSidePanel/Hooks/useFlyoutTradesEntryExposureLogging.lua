local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent

local React = require(parent.React)
local useDrawerVisible = require(parent.Drawer).Hooks.useDrawerVisible
local logFlyoutTradesEntryExposure = require(FlyoutSidePanel.Utils.logFlyoutTradesEntryExposure)

local function useFlyoutTradesEntryExposureLogging()
	local drawerVisible = useDrawerVisible()
	React.useEffect(function()
		if drawerVisible then
			logFlyoutTradesEntryExposure()
		end
	end, { drawerVisible })
end

return useFlyoutTradesEntryExposureLogging