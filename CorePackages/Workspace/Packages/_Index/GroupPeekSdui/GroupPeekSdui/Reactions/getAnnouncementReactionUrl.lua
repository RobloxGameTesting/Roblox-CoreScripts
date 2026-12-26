local GroupPeekSdui = script:FindFirstAncestor("GroupPeekSdui")
local parent = GroupPeekSdui.Parent

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local Url = require(parent.Http).Url

local function getAnnouncementReactionUrl(p)
	local urlBuilder = UrlBuilder.new({
		base = Url.GROUPS_URL,
		path = "v1/groups/{groupId}/announcements/{announcementId}/messages/{messageId}/reactions/{emoteId}",
	})

	return urlBuilder(p)
end

return getAnnouncementReactionUrl