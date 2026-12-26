local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent

local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local function useIsUserBlocked(key: string)
	return useSelector(function(p): boolean
		local playerContextualMenu = p.PlayerContextualMenu
		if not playerContextualMenu then
			return false
		end

		local userBlocking = playerContextualMenu.UserBlocking

		local isBlockedByMe
		if userBlocking then
			isBlockedByMe = userBlocking.isBlockedByMe
		else
			isBlockedByMe = playerContextualMenu.IsBlockedByMe
		end

		return if isBlockedByMe then isBlockedByMe[key] == true else false
	end)
end

return useIsUserBlocked