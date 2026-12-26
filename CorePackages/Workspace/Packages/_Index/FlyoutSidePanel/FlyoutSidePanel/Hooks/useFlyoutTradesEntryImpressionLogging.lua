local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent

local React = require(parent.React)
local useDrawerVisible = require(parent.Drawer).Hooks.useDrawerVisible
local FlyoutAnalytics = require(FlyoutSidePanel.Analytics.FlyoutAnalytics)
local FlyoutContentSettings = require(FlyoutSidePanel.Config.FlyoutContentSettings)

local function useFlyoutTradesEntryImpressionLogging(items)
	local drawerVisible = useDrawerVisible()
	local ref = React.useRef(false)

	local found = false
	for _, item in items do
		if item.itemType == FlyoutContentSettings.ItemType.Trades then
			found = true
			break
		end
	end

	React.useEffect(function()
		if not drawerVisible then
			ref.current = false
			return
		end
		if found and not ref.current then
			ref.current = true
			FlyoutAnalytics.onFlyoutContentItemImpressed({
				integrationId = FlyoutContentSettings.ItemType.Trades,
				source = "impression",
			})
		end
	end, { drawerVisible, found })
end

return useFlyoutTradesEntryImpressionLogging