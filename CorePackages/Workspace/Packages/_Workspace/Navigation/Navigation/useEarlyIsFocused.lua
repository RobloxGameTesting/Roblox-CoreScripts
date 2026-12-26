local Navigation = script:FindFirstAncestor("Navigation")
local parent = Navigation.Parent

local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)

local useNavigation = require(script.Parent.useNavigation)

local function useEarlyIsFocused()
	local navigation = useNavigation()

	local state, setState = React.useState(navigation.isFocused())

	React.useEffect(function()
		setState(navigation.isFocused())

		local listener = navigation.addListener(RoactNavigation.Events.WillFocus, function()
			setState(true)
		end)

		local listener2 = navigation.addListener(RoactNavigation.Events.WillBlur, function()
			setState(false)
		end)

		return function()
			listener.remove()
			listener2.remove()
		end
	end, { navigation })

	return state
end

return useEarlyIsFocused