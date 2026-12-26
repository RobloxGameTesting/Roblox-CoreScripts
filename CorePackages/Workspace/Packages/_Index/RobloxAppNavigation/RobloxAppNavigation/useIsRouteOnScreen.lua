local RobloxAppNavigation = script:FindFirstAncestor("RobloxAppNavigation")
local parent = RobloxAppNavigation.Parent

local React = require(parent.React)
local useNavigation = require(parent.Navigation).useNavigation
local useEarlyIsFocused = require(parent.Navigation).useEarlyIsFocused
local getCurrentNavigationState = require(parent.Navigation).getCurrentNavigationState
local OnScreenContext = require(script.Parent.OnScreenContext)

local defineFastFlag = game:DefineFastFlag("EnableOnScreenAPICheckDescendants", false)

local function useIsRouteOnScreen()
	local navigation = useNavigation()
	local key = if navigation.state then navigation.state.key else nil
	local onScreen = React.useContext(OnScreenContext)
	local earlyIsFocused = useEarlyIsFocused()
	if onScreen ~= nil and onScreen.isOnScreen ~= nil then
		if defineFastFlag then
			local flag = onScreen.currentRouteKey == nil or onScreen.currentRouteKey == key
			if not flag and navigation.state then
				flag = onScreen.currentRouteKey == getCurrentNavigationState(navigation.state).key
			end
			return onScreen.isOnScreen == true and flag
		end
		return onScreen.isOnScreen == true and (onScreen.currentRouteKey == nil or onScreen.currentRouteKey == key)
	end

	return earlyIsFocused
end

return useIsRouteOnScreen