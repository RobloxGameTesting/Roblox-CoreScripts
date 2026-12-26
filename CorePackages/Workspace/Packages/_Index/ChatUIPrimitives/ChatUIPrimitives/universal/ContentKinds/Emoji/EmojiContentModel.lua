local Types = require(script.Parent.Parent.Parent.Types)
local EmojiTypes = require(script.Parent.EmojiTypes)

local EmojiContentModel = {}

function EmojiContentModel.detailFromEmoji(emojiId: string, unicode: string?, name: string?)
	return {
		fallbackText = if unicode ~= nil and unicode ~= "" then unicode else nil,
		emojiId = emojiId,
		unicode = unicode,
		name = name,
	}
end

function EmojiContentModel.fromEmoji(emojiId: string, unicode: string?, name: string?)
	return {
		emoji = EmojiContentModel.detailFromEmoji(emojiId, unicode, name),
	}
end

function EmojiContentModel.draftFromEmoji(emojiId: string, unicode: string)
	return {
		emoji = {
			emojiId = emojiId,
			unicode = unicode,
		},
	}
end

function EmojiContentModel.getDisplayText(data)
	if data.unicode ~= nil and data.unicode ~= "" then
		return data.unicode
	end
	if data.fallbackText ~= nil and data.fallbackText ~= "" then
		return data.fallbackText
	end
	return data.name or ""
end

function EmojiContentModel.getDetail(p)
	return p.emoji
end

function EmojiContentModel.getDraft(p)
	return p.emoji
end

function EmojiContentModel.fromDraft(p)
	local draft = EmojiContentModel.getDraft(p)
	if draft == nil then
		return nil
	end
	return EmojiContentModel.fromEmoji(draft.emojiId, draft.unicode, nil)
end

return EmojiContentModel