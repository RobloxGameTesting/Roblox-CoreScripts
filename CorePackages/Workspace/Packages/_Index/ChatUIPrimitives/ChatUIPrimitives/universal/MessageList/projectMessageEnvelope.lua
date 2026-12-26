local Types = require(script.Parent.Parent.Types)
local PlainTextContentModel = require(script.Parent.Parent.ContentKinds.PlainText.PlainTextContentModel)
local PresetContentModel = require(script.Parent.Parent.ContentKinds.Preset.PresetContentModel)
local EmojiContentModel = require(script.Parent.Parent.ContentKinds.Emoji.EmojiContentModel)

local function contentFromDraft(content) -- 1 equivalent call inferred from this helper
	local plainTextContentModel = PlainTextContentModel.fromDraft(content)
	if plainTextContentModel ~= nil then
		return plainTextContentModel
	end
	local presetContentModel = PresetContentModel.fromDraft(content)
	if presetContentModel ~= nil then
		return presetContentModel
	end
	local emojiContentModel = EmojiContentModel.fromDraft(content)
	if emojiContentModel ~= nil then
		return emojiContentModel
	end
	return nil
end

local function projectMessageEnvelope(data)
	local payload = data.payload
	if payload.kind == "message" then
		local message = payload.message
		return {
			id = data.stableId,
			sourceMessageId = message.id,
			sentAtUnixMilliseconds = message.sentAtUnixMilliseconds,
			author = message.author,
			contents = message.contents,
			repliesTo = message.repliesTo,
			deliveryState = nil,
		}
	end

	local payload2 = data.payload
	local contents = {}
	for _, content in payload2.draft.contents do
		local content2 = contentFromDraft(content) -- inferred equivalent call
		if content2 ~= nil then
			table.insert(contents, content2)
		end
	end

	return {
		id = data.stableId,
		sourceMessageId = nil,
		sentAtUnixMilliseconds = data.delivery.attemptedAtUnixMilliseconds,
		author = payload2.author,
		contents = contents,
		repliesTo = nil,
		deliveryState = data.delivery.state,
	}
end

return projectMessageEnvelope