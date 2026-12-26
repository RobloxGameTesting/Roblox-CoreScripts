local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)

local function createPagesNavigator(p, p2, p3)
	local switchRouter = RoactNavigation.SwitchRouter(p2, {
		initialRouteName = if p3 then p3.initialRouteName else nil,
	})
	return RoactNavigation.createNavigator(p, switchRouter, {})
end

return createPagesNavigator