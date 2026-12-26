local Types = require(script.Parent.Types)
local PlainTextContentModel = require(script.Parent.ContentKinds.PlainText.PlainTextContentModel)
local PlainTextTypes = require(script.Parent.ContentKinds.PlainText.PlainTextTypes)
local PresetContentModel = require(script.Parent.ContentKinds.Preset.PresetContentModel)
local PresetTypes = require(script.Parent.ContentKinds.Preset.PresetTypes)
local EmojiTypes = require(script.Parent.ContentKinds.Emoji.EmojiTypes)
local EmojiContentModel = require(script.Parent.ContentKinds.Emoji.EmojiContentModel)

local MessageDraftModel = {}

function MessageDraftModel.fromPlainText(p: string)
	return {
		contents = { PlainTextContentModel.draftFromText(p) },
	}
end

function MessageDraftModel.fromPreset(a: string, b: string)
	return {
		contents = { PresetContentModel.draftFromPreset(a, b) },
	}
end

local function singleContentItem(p) -- 3 equivalent calls inferred from this helper
	if typeof(p) ~= "table" then
		return nil
	end
	local contents = p.contents
	if typeof(contents) ~= "table" or #contents ~= 1 then
		return nil
	end
	local content = contents[1]
	if typeof(content) ~= "table" then
		return nil
	end
	return content
end

local function onlyField(content, key: string) -- 3 equivalent calls inferred from this helper
	local item = content[key]
	if item == nil then
		return nil
	end
	for k in content do
		if k ~= key then
			return nil
		end
	end
	return item
end

local function isValidPlainTextPayload(item): boolean -- 1 equivalent call inferred from this helper
	local validDraft = PlainTextTypes.isValidDraft(item)
	return validDraft == true
end

local function isValidPresetPayload(item): boolean -- 1 equivalent call inferred from this helper
	local validDraft = PresetTypes.isValidDraft(item)
	return validDraft == true
end

local function isValidEmojiPayload(item): boolean -- 1 equivalent call inferred from this helper
	local validDraft = EmojiTypes.isValidDraft(item)
	return validDraft == true
end

function MessageDraftModel.toPlainText(p)
	local content = singleContentItem(p) -- inferred equivalent call
	if content == nil then
		return nil
	end
	local item = onlyField(content, "plainText") -- inferred equivalent call
	if not isValidPlainTextPayload(item) then -- inferred equivalent call
		return nil
	end
	return item.text
end

function MessageDraftModel.toPreset(p)
	local content = singleContentItem(p) -- inferred equivalent call
	if content == nil then
		return nil
	end
	local item = onlyField(content, "preset") -- inferred equivalent call
	if not isValidPresetPayload(item) then -- inferred equivalent call
		return nil
	end
	return item
end

function MessageDraftModel.fromEmoji(a: string, b: string)
	return {
		contents = { EmojiContentModel.draftFromEmoji(a, b) },
	}
end

function MessageDraftModel.toEmoji(p)
	local content = singleContentItem(p) -- inferred equivalent call
	if content == nil then
		return nil
	end
	local item = onlyField(content, "emoji") -- inferred equivalent call
	if not isValidEmojiPayload(item) then -- inferred equivalent call
		return nil
	end
	return item
end

return MessageDraftModel