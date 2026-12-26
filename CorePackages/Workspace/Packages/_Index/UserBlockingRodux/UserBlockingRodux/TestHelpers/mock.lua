local UserBlockingRodux = script:FindFirstAncestor("UserBlockingRodux")
local parent = UserBlockingRodux.Parent
local Rodux = require(parent.Rodux)

local actionCreator = Rodux.makeActionCreator("BLOCK_USER_BY_ID_SUCCEEDED_ACTION", function(p)
	return {
		responseBody = {},
		namedIds = { users = p.userId },
	}
end)

local actionCreator2 = Rodux.makeActionCreator("UNBLOCK_USER_BY_ID_SUCCEEDED_ACTION", function(p)
	return {
		responseBody = {},
		namedIds = { users = p.userId },
	}
end)

local actionCreator3 = Rodux.makeActionCreator("IS_BLOCKED_BY_ID_SUCCEEDED_ACTION", function(p)
	return {
		responseBody = true,
		namedIds = { users = p.userId },
	}
end)

return {
	mockBlockUserById = "BLOCK_USER_BY_ID_SUCCEEDED_ACTION",
	mockUnblockUserById = "UNBLOCK_USER_BY_ID_SUCCEEDED_ACTION",
	mockIsBlockedById = "IS_BLOCKED_BY_ID_SUCCEEDED_ACTION",
	mockBlockUserByIdAction = actionCreator,
	mockUnblockUserByIdAction = actionCreator2,
	mockIsBlockedByIdAction = actionCreator3,
}