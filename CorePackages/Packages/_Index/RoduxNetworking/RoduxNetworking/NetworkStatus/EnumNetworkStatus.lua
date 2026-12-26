local EnumNetworkStatus = {}

local dict = {
	NotStarted = "NotStarted",
	Fetching = "Fetching",
	Done = "Done",
	Failed = "Failed",
}

setmetatable(EnumNetworkStatus, {
	__newindex = function(self, _, _) end,
	__index = function(self, key)
		assert(dict[key] ~= nil, "EnumNetworkStatus has no value: " .. tostring(key))
		return dict[key]
	end,
})

return EnumNetworkStatus