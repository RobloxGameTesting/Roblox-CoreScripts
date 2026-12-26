local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local MomentsTypes = require(parent.MomentsTypes)
local isCanonicalNonzeroUuid = require(script.Parent.isCanonicalNonzeroUuid)

local function decodeReactions(reactions)
	if type(reactions) ~= "table" or type(reactions.counts) ~= "table" then
		return nil
	end

	local counts = {}
	local byEmoteId = {}
	local len = #reactions.counts
	local count = 0
	for i, count2 in reactions.counts do
		if
			type(i) ~= "number"
			or i % 1 ~= 0
			or i < 1
			or i > len
			or type(count2) ~= "table"
			or not isCanonicalNonzeroUuid(count2.emoteId)
			or type(count2.count) ~= "number"
			or count2.count < 0
			or count2.count % 1 ~= 0
			or byEmoteId[count2.emoteId] ~= nil
		then
			return nil
		end

		count += 1
		byEmoteId[count2.emoteId] = count2.count
		table.insert(counts, {
			emoteId = count2.emoteId,
			count = count2.count,
		})
	end
	if count ~= len then
		return nil
	end

	local userReaction
	if reactions.userReaction ~= nil then
		if
			type(reactions.userReaction) ~= "table"
			or not isCanonicalNonzeroUuid(reactions.userReaction.emoteId)
			or (byEmoteId[reactions.userReaction.emoteId] or 0) <= 0
		then
			return nil
		end
		userReaction = { emoteId = reactions.userReaction.emoteId }
	end

	return {
		counts = counts,
		userReaction = userReaction,
	}
end

local function convertApiCommentToComment(data)
	if type(data) ~= "table" then
		return nil
	end

	if type(data.commentId) ~= "string" or data.commentId == "" then
		return nil
	end
	if type(data.feedItemId) ~= "string" or data.feedItemId == "" then
		return nil
	end
	if type(data.authorUserId) ~= "string" or data.authorUserId == "" then
		return nil
	end
	if type(data.text) ~= "string" then
		return nil
	end
	if type(data.createdAt) ~= "string" or data.createdAt == "" then
		return nil
	end
	if data.isAuthoredByViewer ~= nil and type(data.isAuthoredByViewer) ~= "boolean" then
		return nil
	end

	return {
		commentId = data.commentId,
		feedItemId = data.feedItemId,
		status = "Active",
		author = { userId = data.authorUserId },
		text = data.text,

		translatedText = if type(data.translatedText) == "string" and data.translatedText ~= "" and data.translatedText ~= data.text
			then data.translatedText
			else nil,

		createdAt = data.createdAt,
		editedAt = nil,
		isAuthoredByViewer = data.isAuthoredByViewer == true,
		reactions = if data.reactions ~= nil then decodeReactions(data.reactions) else nil,
	}
end

return convertApiCommentToComment