local SocialTabsPage = script:FindFirstAncestor("SocialTabsPage")

local TabConfig = require(SocialTabsPage.Common.TabConfig)

local SocialTabsPageRouter = {}
for _, v in TabConfig.routeOrder do
	table.insert(SocialTabsPageRouter, {
		[v.id] = { getScreen = v.getScreen },
	})
end

return SocialTabsPageRouter