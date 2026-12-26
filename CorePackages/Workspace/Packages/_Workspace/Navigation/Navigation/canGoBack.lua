local Navigation = script:FindFirstAncestor("Navigation")
local parent = Navigation.Parent
local RoactNavigation = require(parent.RoactNavigation)
local Actions = RoactNavigation.Actions
local types = require(script.Parent.types)
local getRootNavigation = require(script.Parent.getRootNavigation)

local function canGoBack(p): boolean
	local rootNavigation = getRootNavigation(p)
	local state = rootNavigation.state

	return state ~= rootNavigation.router.getStateForAction(Actions.back({ key = false }), state)
end
return canGoBack