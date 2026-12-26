local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local FFlagExpChatMessageListTranslationAndRephrase = require(ChatUIPrimitives.Flags.FFlagExpChatMessageListTranslationAndRephrase)
local Types = require(script.Parent.Parent.Parent.Types)
local PlainTextTypes = require(script.Parent.PlainTextTypes)

local PlainTextContentModel = {}

function PlainTextContentModel.detailFromText(text: string, p)
	local v = if FFlagExpChatMessageListTranslationAndRephrase then p else nil
	return {
		fallbackText = text,
		displayText = {
			text = text,
			locale = if v ~= nil then v.locale else nil,
		},
		translatedText = if v ~= nil then v.translatedText else nil,
		originalText = if v ~= nil then v.originalText else nil,
		wasRewritten = v ~= nil and v.wasRewritten == true,
	}
end

function PlainTextContentModel.fromText(text: string, p)
	return {
		plainText = PlainTextContentModel.detailFromText(text, p),
	}
end

function PlainTextContentModel.draftFromText(text: string)
	return {
		plainText = { text = text },
	}
end

function PlainTextContentModel.getDetail(p)
	return p.plainText
end

function PlainTextContentModel.getDraft(p)
	return p.plainText
end

function PlainTextContentModel.fromDraft(p)
	local draft = PlainTextContentModel.getDraft(p)
	if draft == nil then
		return nil
	end
	return PlainTextContentModel.fromText(draft.text)
end

return PlainTextContentModel