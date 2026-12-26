local RetrievalStatus = {}

local dict = {
	NotStarted = "NotStarted",
	Fetching = "Fetching",
	Done = "Done",
	Failed = "Failed",
}

setmetatable(RetrievalStatus, {
	__newindex = function(self, _, _) end,
	__index = function(self, key)
		assert(dict[key] ~= nil, "RetrievalStatus Enum has no value: " .. tostring(key))
		return dict[key]
	end,
})

return RetrievalStatus