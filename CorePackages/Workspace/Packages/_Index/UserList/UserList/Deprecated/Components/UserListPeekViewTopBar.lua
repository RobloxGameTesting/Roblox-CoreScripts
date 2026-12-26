local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local Foundation = require(parent.Foundation)

local RobloxAppHooks = require(parent.RobloxAppHooks)
local useTopBarHeight = RobloxAppHooks.useTopBarHeight
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local View = Foundation.View
local IconButton = Foundation.IconButton

local function UserListPeekViewTopBar(p)
	local yOffset = useSelector(function(p)
		return p.TopBar.statusBarHeight
	end)
	local topBarHeight = useTopBarHeight()

	local onActivated = React.useCallback(function()
		p.navigateBack()
	end, { p.navigateBack })

	return React.createElement(View, {
		tag = "bg-surface-100",
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(0, 0, 0, topBarHeight),
		Active = true,
		BorderSizePixel = 0,
	}, {
		LeftNavigationButton = React.createElement(IconButton, {
			Position = UDim2.new(0, 15, 0, yOffset),
			BackgroundTransparency = 1,
			onActivated = onActivated,
			icon = "icons/navigation/close",
		}),
	})
end

return UserListPeekViewTopBar