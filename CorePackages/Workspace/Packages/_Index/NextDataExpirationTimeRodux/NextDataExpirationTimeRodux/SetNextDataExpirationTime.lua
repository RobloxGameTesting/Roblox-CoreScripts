local NextDataExpirationTimeRodux = script:FindFirstAncestor("NextDataExpirationTimeRodux")
local parent = NextDataExpirationTimeRodux.Parent
local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(key: string, nextDataExpirationTime: number, namespace: string?)
	assert(type(key) == "string", "SetNextDataExpirationTime: key must be a string!")
	assert(
		type(nextDataExpirationTime) == "number" and nextDataExpirationTime > 0,
		"SetNextDataExpirationTime: nextDataExpirationTime must be a positive number!"
	)

	return {
		key = key,
		nextDataExpirationTime = nextDataExpirationTime,
		namespace = namespace,
	}
end)