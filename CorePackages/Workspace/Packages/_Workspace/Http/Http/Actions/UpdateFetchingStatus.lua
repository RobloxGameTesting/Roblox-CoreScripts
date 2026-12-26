local Http = script:FindFirstAncestor("Http")
local parent = Http.Parent

local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(key, status)
	return {
		key = key,
		status = status,
	}
end)