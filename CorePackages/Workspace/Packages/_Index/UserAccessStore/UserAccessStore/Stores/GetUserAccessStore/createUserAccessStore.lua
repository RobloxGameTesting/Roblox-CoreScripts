local UserAccessStore = script:FindFirstAncestor("UserAccessStore")
local parent = UserAccessStore.Parent

local Signals = require(parent.Signals)
local SignalsUtils = require(parent.SignalsUtils)
local createSessionScopedSignal = SignalsUtils.createSessionScopedSignal

return function()
	local sessionScopedSignal, setUserAccessRestrictionDetail = createSessionScopedSignal(nil)

	local function reset()
		setUserAccessRestrictionDetail(nil)
	end

	return {
		getUserAccessRestrictionDetail = sessionScopedSignal,
		setUserAccessRestrictionDetail = setUserAccessRestrictionDetail,
		reset = reset,
	}
end