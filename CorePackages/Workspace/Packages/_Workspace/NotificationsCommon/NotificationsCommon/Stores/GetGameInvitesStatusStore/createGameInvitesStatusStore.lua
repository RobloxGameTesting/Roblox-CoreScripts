local NotificationsCommon = script:FindFirstAncestor("NotificationsCommon")
local parent = NotificationsCommon.Parent

local Signals = require(parent.Signals)
local createSessionScopedSignal = require(parent.SignalsUtils).createSessionScopedSignal

return function()
	local sessionScopedSignal, fn = createSessionScopedSignal({})

	local function receivedUserInviteStatus(p, userId: string)
		local text = tostring(p)
		fn(function(p)
			local clone = table.clone(p)
			clone[text] = userId
			return clone
		end)
	end

	local function reset()
		fn({})
	end

	return {
		getGameInvitesStatus = sessionScopedSignal,
		receivedUserInviteStatus = receivedUserInviteStatus,
		reset = reset,
	}
end