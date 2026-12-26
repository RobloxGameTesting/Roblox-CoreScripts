local UserBlockingRodux = script:FindFirstAncestor("UserBlockingRodux")
local parent = UserBlockingRodux.Parent
local Rodux = require(parent.Rodux)
local Cryo = require(parent.Cryo)

return function(p)
	local userBlockingNetworking = p.userBlockingNetworking

	return Rodux.createReducer({}, {
		[userBlockingNetworking.BlockUserById.Succeeded.name] = function(p, p2)
			local users = tostring(p2.namedIds.users)
			return Cryo.Dictionary.join(p, { [users] = true })
		end,
		[userBlockingNetworking.UnblockUserById.Succeeded.name] = function(p, p2)
			local users = tostring(p2.namedIds.users)
			return Cryo.Dictionary.join(p, { [users] = false })
		end,
		[userBlockingNetworking.IsBlockedById.Succeeded.name] = function(p, p2)
			local users = tostring(p2.namedIds.users)
			local responseBody = p2.responseBody or false
			return Cryo.Dictionary.join(p, { [users] = responseBody })
		end,
	})
end