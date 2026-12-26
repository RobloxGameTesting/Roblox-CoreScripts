local GroupPeekSdui = script:FindFirstAncestor("GroupPeekSdui")
local parent = GroupPeekSdui.Parent

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local Url = require(parent.Http).Url

local function getGroupPeekPageUrl(groupId: string)
	local urlBuilder = UrlBuilder.new({
		base = Url.GROUPS_URL,
		path = "v1/groups/{groupId}/pages/peek",
	})

	return urlBuilder({ groupId = groupId })
end

return getGroupPeekPageUrl