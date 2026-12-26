local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local React = require(parent.React)
local RobloxAppNavigation = require(parent.RobloxAppNavigation)

local SharedFlags = require(parent.SharedFlags)
local FFlagNavigationCommandHandle = SharedFlags.FFlagNavigationCommandHandle

local OnScreenStore = require(script.Parent.Parent.Stores.OnScreenStore)

local OnScreenContext = RobloxAppNavigation.OnScreenContext

local function OnScreenCardProvider(props)
	local current = props.value

	local ref = React.useRef(nil)
	local refCurrent = ref.current
	if
		current ~= nil
		and refCurrent ~= nil
		and refCurrent.isOnScreen == current.isOnScreen
		and refCurrent.currentRouteKey == current.currentRouteKey
	then
		current = refCurrent
	elseif current ~= nil then
		ref.current = current
	end

	if FFlagNavigationCommandHandle then
		React.useEffect(function()
			if current ~= nil and current.isOnScreen == true and current.currentRouteKey ~= nil then
				local currentRouteKey = current.currentRouteKey
				OnScreenStore.setRouteOnScreen(currentRouteKey, current)
				return function()
					OnScreenStore.setRouteOnScreen(currentRouteKey, nil)
				end
			end

			return function() end
		end, { current })
	end

	return React.createElement(OnScreenContext.Provider, { value = current }, props.children)
end

return OnScreenCardProvider