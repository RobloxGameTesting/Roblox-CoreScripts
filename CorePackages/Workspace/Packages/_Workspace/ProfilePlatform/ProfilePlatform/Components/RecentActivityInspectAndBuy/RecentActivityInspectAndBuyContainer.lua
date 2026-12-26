local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local useNavigation = require(parent.Navigation).useNavigation

local RecentActivityInspectAndBuyView = require(script.Parent.RecentActivityInspectAndBuyView)
local useRecentActivityInspectAndBuyViewModel = require(script.Parent.useRecentActivityInspectAndBuyViewModel)

local v = {}

local function RecentActivityInspectAndBuyContainer()
	local navigation = useNavigation()

	local onClose = React.useCallback(function()
		navigation.goBack()
	end, { navigation })

	local recentActivityInspectAndBuyViewModel = useRecentActivityInspectAndBuyViewModel({
		assetIds = navigation.getParam("assetIds") or v,
		onClose = onClose,
	})

	return React.createElement(RecentActivityInspectAndBuyView, recentActivityInspectAndBuyViewModel)
end

return RecentActivityInspectAndBuyContainer