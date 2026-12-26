local Navigation = script:FindFirstAncestor("Navigation")
local parent = Navigation.Parent

local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)
local useNavigation = require(script.Parent.useNavigation)

local function useNavigationFocus()
	local navigation = useNavigation()

	local state, setState = React.useState(navigation.isFocused())

	React.useEffect(function()
		local listener = navigation.addListener(RoactNavigation.Events.WillFocus, function()
			setState(true)
		end)
		local listener2 = navigation.addListener(RoactNavigation.Events.WillBlur, function()
			setState(false)
		end)
		setState(navigation.isFocused())

		return function()
			listener.remove()
			listener2.remove()
		end
	end, {})

	return state
end

return useNavigationFocus