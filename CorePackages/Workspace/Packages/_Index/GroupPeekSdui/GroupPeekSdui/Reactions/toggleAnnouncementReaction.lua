local GroupPeekSdui = script:FindFirstAncestor("GroupPeekSdui")
local parent = GroupPeekSdui.Parent

local Promise = require(parent.Promise)
local SduiSharedContent = require(parent.SduiSharedContent)

local AnnouncementReactionRequests = require(GroupPeekSdui.Reactions.AnnouncementReactionRequests)

local function toggleAnnouncementReaction(data)
	local parts = string.split(data.entityId, "/")
	if #parts ~= 3 or table.find(parts, "") ~= nil then
		return Promise.reject(`entityId must be groupId/announcementId/messageId: {data.entityId}`)
	end

	local v = {
		groupId = parts[1],
		announcementId = parts[2],
		messageId = parts[3],
		emoteId = data.emoteId,
	}
	if data.shouldAdd then
		return (AnnouncementReactionRequests.addAnnouncementReaction(v))
	end
	return (AnnouncementReactionRequests.removeAnnouncementReaction(v))
end

return toggleAnnouncementReaction