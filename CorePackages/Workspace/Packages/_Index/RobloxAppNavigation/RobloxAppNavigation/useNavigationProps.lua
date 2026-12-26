local RobloxAppNavigation = script:FindFirstAncestor("RobloxAppNavigation")
local parent = RobloxAppNavigation.Parent

local useNavigation = require(parent.Navigation).useNavigation

local types = require(script.Parent.types)

local function useNavigationProps(callback)
	local navigation = useNavigation()
	return callback(navigation.getParam("detail"), navigation.getParam("extraProps", {}), navigation)
end

return useNavigationProps