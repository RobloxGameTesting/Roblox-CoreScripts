local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local function registerOverviewPaneActions()
	require(parent.GroupPeekSdui).registerGroupAnnouncementActions()
end

return registerOverviewPaneActions