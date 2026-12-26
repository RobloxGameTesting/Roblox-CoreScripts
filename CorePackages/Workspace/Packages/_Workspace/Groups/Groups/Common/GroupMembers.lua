local Groups = script:FindFirstAncestor("Groups")
local getGroupSduiPageConfig = require(Groups.Common.getGroupSduiPageConfig)
local fetchGroupSduiPage = require(Groups.Common.fetchGroupSduiPage)

return table.freeze({
	getPageConfig = function(p: string, p2: string, p3: string?)
		return getGroupSduiPageConfig.getGroupSduiPageConfig("members", p, p2, nil, p3)
	end,
	fetchPage = fetchGroupSduiPage,
})