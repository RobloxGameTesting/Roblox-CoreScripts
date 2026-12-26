local FetchStatusRodux = script:FindFirstAncestor("FetchStatusRodux")
local parent = FetchStatusRodux.Parent

local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(fetchNamespace, fetchKey, fetchStatus)
	return {
		fetchNamespace = fetchNamespace,
		fetchKey = fetchKey,
		fetchStatus = fetchStatus,
	}
end)