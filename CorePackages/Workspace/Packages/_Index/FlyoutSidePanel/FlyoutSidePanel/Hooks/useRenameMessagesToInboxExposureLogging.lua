local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent

local React = require(parent.React)
local useDrawerVisible = require(parent.Drawer).Hooks.useDrawerVisible
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local FlyoutContentSettings = require(FlyoutSidePanel.Config.FlyoutContentSettings)
local logRenameMessagesToInboxExposure = require(FlyoutSidePanel.Utils.logRenameMessagesToInboxExposure)

local function useRenameMessagesToInboxExposureLogging(items)
	local drawerVisible = useDrawerVisible()
	local result = useSelector(function(p)
		return p.LocalUserId
	end)
	React.useEffect(function()
		if not drawerVisible then
			return
		end
		for _, item in items do
			if item.itemType == FlyoutContentSettings.ItemType.Messages then
				logRenameMessagesToInboxExposure("SidePanel", result)
				return
			end
		end
	end, { drawerVisible, items, result })
end

return useRenameMessagesToInboxExposureLogging