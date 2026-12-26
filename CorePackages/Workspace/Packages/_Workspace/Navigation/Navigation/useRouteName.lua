local Navigation = script:FindFirstAncestor("Navigation")
local parent = Navigation.Parent

local FFlagOptionalNavigation = require(parent.SharedFlags).FFlagOptionalNavigation

local useNavigation = require(script.Parent.useNavigation)

local function useRouteName()
	local navigation = useNavigation()

	if FFlagOptionalNavigation and navigation == nil then
		return nil
	end
	return navigation.state.routeName
end

return useRouteName