local SocialTabsPage = script:FindFirstAncestor("SocialTabsPage")
local parent = SocialTabsPage.Parent

local React = require(parent.React)
local SocialTabsContext = require(script.Parent.SocialTabsContext)

local function useSocialTabsContext()
	local socialTabs = React.useContext(SocialTabsContext)
	assert(socialTabs ~= nil, "useSocialTabsContext must be used within a SocialTabsContext.Provider")
	return socialTabs
end

return useSocialTabsContext