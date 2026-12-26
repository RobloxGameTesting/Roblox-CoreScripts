local Http = script:FindFirstAncestor("Http")
local parent = Http.Parent

local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(fetchingStatuses, shouldImmediatelyDispatch: boolean?)
	return {
		fetchingStatuses = fetchingStatuses,
		shouldImmediatelyDispatch = shouldImmediatelyDispatch or false,
	}
end)