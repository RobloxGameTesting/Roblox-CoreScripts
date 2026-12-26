local SocialTabsPage = script:FindFirstAncestor("SocialTabsPage")
local parent = SocialTabsPage.Parent

local SocialCommon = require(parent.SocialCommon)
local useIsWideMode = SocialCommon.Hooks.useIsWideMode

local function usePageSize(): number
	local isWideMode = useIsWideMode()
	return if isWideMode then 50 else 25
end

return usePageSize