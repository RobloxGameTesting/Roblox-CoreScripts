local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableBlackbirdCheck = SharedFlags.FFlagEnableBlackbirdCheck

local function useHasRobloxSubscription()
	if not FFlagEnableBlackbirdCheck then
		return false
	end
	return useSelector(function(p)
		local user = p.Users[p.LocalUserId]
		return user and user.hasRobloxSubscription == true or false
	end)
end

return useHasRobloxSubscription