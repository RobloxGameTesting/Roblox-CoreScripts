local UserBlockingRodux = script:FindFirstAncestor("UserBlockingRodux")

local isBlockedByMe = require(UserBlockingRodux.Reducers.UserBlocking.isBlockedByMe)

local v = { isBlockedByMe = {} }

return function(p)
	local blockedByMe = isBlockedByMe(p)

	return function(p, p2)
		return {
			isBlockedByMe = blockedByMe((p or v).isBlockedByMe, p2),
		}
	end
end