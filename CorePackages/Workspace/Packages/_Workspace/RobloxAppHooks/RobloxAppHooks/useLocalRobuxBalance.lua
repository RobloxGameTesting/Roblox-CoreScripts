local RobloxAppHooks = script:FindFirstAncestor("RobloxAppHooks")
local parent = RobloxAppHooks.Parent
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useLocalUserId = require(script.Parent.useLocalUserId)

return function()
	local localUserId = useLocalUserId()
	return useSelector(function(p)
		return p.UserRobux[localUserId]
	end)
end