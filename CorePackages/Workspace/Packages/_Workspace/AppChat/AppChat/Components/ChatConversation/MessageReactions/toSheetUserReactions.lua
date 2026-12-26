local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local Reactions = require(parent.Reactions)
local ReactionsUserList = require(parent.ReactionsUserList)

local function toSheetUserReactions(items, userId, callback)
	local dict = {}
	for _, item in items do
		local result = callback(item.emote_id)
		if result ~= nil then
			local v = dict[result] or {}
			dict[result] = v
			local reactions_page = item.reactions_page
			if reactions_page ~= nil then
				table.move(reactions_page.reactors, 1, #reactions_page.reactors, #v + 1, v)
			end
		end
	end

	local sheetUserReactions = {}
	local topReactions = Reactions.Utils.getTopReactions(userId, math.huge)
	for _, reactionType in topReactions.reactions do
		local v = dict[reactionType] or {}

		for i = #v, 1, -1 do
			table.insert(sheetUserReactions, {
				userId = tostring(v[i].user_id),
				reactionType = reactionType,
			})
		end
	end
	return sheetUserReactions
end

return toSheetUserReactions