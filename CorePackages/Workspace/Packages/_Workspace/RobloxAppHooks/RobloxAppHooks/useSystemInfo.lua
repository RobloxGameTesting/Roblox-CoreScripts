local RobloxAppHooks = script:FindFirstAncestor("RobloxAppHooks")
local parent = RobloxAppHooks.Parent
local AppSystemInfo = require(parent.RoactServiceTags).AppSystemInfo
local useRoactService = require(RobloxAppHooks.useRoactService)

local function useSystemInfo()
	return useRoactService(AppSystemInfo)
end

return useSystemInfo