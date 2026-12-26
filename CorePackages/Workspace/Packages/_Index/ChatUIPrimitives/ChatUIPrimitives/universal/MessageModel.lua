local HttpService = game:GetService("HttpService")

local Types = require(script.Parent.Types)
local PlainTextContentModel = require(script.Parent.ContentKinds.PlainText.PlainTextContentModel)
local PresetContentModel = require(script.Parent.ContentKinds.Preset.PresetContentModel)
local EmojiContentModel = require(script.Parent.ContentKinds.Emoji.EmojiContentModel)

local MessageModel = {}

local function idFrom(p) -- 3 equivalent calls inferred from this helper
	return p and p.id or HttpService:GenerateGUID(false)
end

function MessageModel.fromPlainText(p: string, p2)
	local sentAtUnixMilliseconds = p2 and p2.sentAtUnixMilliseconds or DateTime.now().UnixTimestampMillis
	return {
		id = idFrom(p2), -- inferred equivalent call
		sentAtUnixMilliseconds = sentAtUnixMilliseconds,
		author = if p2 then p2.author else nil,
		contents = { PlainTextContentModel.fromText(p) },
	}
end

function MessageModel.fromPreset(p: string, p2: string, data)
	local sentAtUnixMilliseconds = data and data.sentAtUnixMilliseconds or DateTime.now().UnixTimestampMillis
	local presetVersion = if data then data.presetVersion else nil
	return {
		id = idFrom(data), -- inferred equivalent call
		sentAtUnixMilliseconds = sentAtUnixMilliseconds,
		author = if data then data.author else nil,
		contents = { PresetContentModel.fromPreset(p, p2, presetVersion) },
	}
end

function MessageModel.fromEmoji(p: string, p2: string?, data)
	local sentAtUnixMilliseconds = data and data.sentAtUnixMilliseconds or DateTime.now().UnixTimestampMillis
	return {
		id = idFrom(data), -- inferred equivalent call
		sentAtUnixMilliseconds = sentAtUnixMilliseconds,
		author = if data then data.author else nil,
		contents = {
			EmojiContentModel.fromEmoji(p, p2, if data then data.name else nil),
		},
	}
end

local function previewText(p)
	local content = p.contents[1]
	if content == nil then
		return ""
	end
	local detail = PlainTextContentModel.getDetail(content)
	if detail ~= nil then
		return detail.fallbackText
	end
	local detail2 = PresetContentModel.getDetail(content)
	if detail2 ~= nil then
		return detail2.fallbackText
	end
	local detail3 = EmojiContentModel.getDetail(content)
	if detail3 ~= nil then
		return EmojiContentModel.getDisplayText(detail3)
	end
	return ""
end

function MessageModel.replyReference(p, label: string?)
	return {
		id = p.id,
		preview = {
			author = p.author,
			fallbackText = previewText(p),
		},
		label = label,
	}
end

return MessageModel