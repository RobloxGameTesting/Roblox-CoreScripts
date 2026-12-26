local SocialTabsPage = script:FindFirstAncestor("SocialTabsPage")
local parent = SocialTabsPage.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local Tabs = Foundation.Tabs
local FillBehavior = Foundation.Enums.FillBehavior
local InputSize = Foundation.Enums.InputSize
local View = Foundation.View

local useNavigation = require(parent.Navigation).useNavigation

local function SocialTabBar(props)
	local navigation = useNavigation()
	local routeName = navigation.state.routes[navigation.state.index].routeName
	local activeTabId, setActiveTabId = React.useState(routeName)

	local onActivated = React.useCallback(function(p)
		setActiveTabId(p)
		navigation.navigate(p)
	end, { navigation })

	React.useEffect(function()
		setActiveTabId(function(p)
			if p ~= routeName then
				return routeName
			end
			return p
		end)
	end, { routeName })

	return React.createElement(View, {
		tag = "size-full-0 auto-y bg-surface-0",
		LayoutOrder = props.layoutOrder,
	}, {
		SocialTabs = React.createElement(Tabs, {
			activeTabId = activeTabId,
			size = InputSize.Medium,
			fillBehavior = FillBehavior.Fill,
			onActivated = onActivated,
			tabs = props.tabs,
		}),
	})
end

return SocialTabBar