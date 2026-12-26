local Package = script.Parent.Parent

local MessageDraftModel = require(Package.ChatUIPrimitives.MessageDraftModel)
local MessageEnvelopeModel = require(Package.ChatUIPrimitives.MessageEnvelopeModel)
local PlainTextContentModel = require(Package.ChatUIPrimitives.PlainTextContentModel)
local PresetContentModel = require(Package.ChatUIPrimitives.PresetContentModel)
local SystemContentModel = require(Package.ChatUIPrimitives.SystemContentModel)

local ChatUIPrimitives = require(Package.ChatUIPrimitives)
local FFlagExpChatTextChannelWindowPlayerRoles = require(Package.SharedFlags).FFlagExpChatTextChannelWindowPlayerRoles
local Message = require(script.Parent.Message)
local stripRichText = require(script.Parent.stripRichText)
local unescapeRichText = require(script.Parent.unescapeRichText)

local function displayNameFromPrefix(prefixText: string?) -- 1 equivalent call inferred from this helper
	if prefixText == nil then
		return ""
	end
	local text = string.gsub(stripRichText(prefixText), "^%s+", "")
	text = string.gsub(text, "[%s:]+$", "")
	return text
end

local function authorOf(data) -- 1 equivalent call inferred from this helper
	if data.senderUserId == nil then
		return nil
	end
	local displayName = displayNameFromPrefix(data.prefixText) -- inferred equivalent call
	local v

	if displayName == "" then
		v = nil
	else
		v = {
			userId = data.senderUserId,
			displayName = displayName,
			roles = if FFlagExpChatTextChannelWindowPlayerRoles then data.roles else nil,
		}
	end

	return v
end

local function isPreset(data): boolean -- 2 equivalent calls inferred from this helper
	return data.presetId ~= nil and data.presetId ~= ""
end

local function plainTextContentOf(data)
	local plainTextContentModel = PlainTextContentModel.fromText(unescapeRichText(data.content))
	local plainText = plainTextContentModel.plainText
	local translation = data.translation
	if translation ~= nil then
		plainText.translatedText = { text = unescapeRichText(translation) }
	end
	if data.wasRewritten then
		plainText.wasRewritten = true
		local originalText = data.originalText
		if originalText ~= nil then
			plainText.originalText = { text = unescapeRichText(originalText) }
		end
	end
	return plainTextContentModel
end

local function draftOf(data) -- 1 equivalent call inferred from this helper
	if isPreset(data) then -- inferred equivalent call
		return MessageDraftModel.fromPreset(data.presetId, unescapeRichText(data.content))
	end
	return MessageDraftModel.fromPlainText(unescapeRichText(data.content))
end

local function toEnvelope(data, sentAtUnixMilliseconds: number)
	if data.messageType ~= "user" then
		local systemContentModel
		if data.textChatMessageInstance ~= nil then
			systemContentModel = SystemContentModel.fromRichText(data.content, data.iconName)
		else
			systemContentModel = SystemContentModel.fromSystem(data.content, data.iconName)
		end
		return MessageEnvelopeModel.incoming({
			id = data.messageId,
			sentAtUnixMilliseconds = sentAtUnixMilliseconds,
			author = nil,
			contents = { systemContentModel },
		})
	end
	local author = authorOf(data) -- inferred equivalent call
	if data.status ~= nil then
		local sending = MessageEnvelopeModel.sending(data.messageId, draftOf(data), author, sentAtUnixMilliseconds) -- inferred equivalent call
		if data.status == "failed" then
			return MessageEnvelopeModel.failed(sending, sentAtUnixMilliseconds)
		end
		return sending
	end

	return MessageEnvelopeModel.incoming({
		id = data.messageId,
		sentAtUnixMilliseconds = sentAtUnixMilliseconds,
		author = author,
		contents = { if isPreset(data) then PresetContentModel.fromPreset( -- inferred equivalent call
				data.presetId,
				unescapeRichText(data.content)
			) else plainTextContentOf(data) },
	})
end

local function sentAtOf(data) -- 1 equivalent call inferred from this helper
	if data.direction == "incoming" then
		return data.payload.message.sentAtUnixMilliseconds
	end
	return data.delivery.attemptedAtUnixMilliseconds
end

local function createProjector()
	local dict = {}
	setmetatable(dict, { __mode = "k" })

	return function(list)
		local result = table.create(#list)
		local foundSentAtUnixMilliseconds = -math.huge

		for k, item in list do
			local sentAtUnixMilliseconds = math.max(item.timestamp.UnixTimestampMillis, foundSentAtUnixMilliseconds + 1)
			foundSentAtUnixMilliseconds = sentAtUnixMilliseconds
			local v = dict[item]
			if v == nil or sentAtOf(v) ~= sentAtUnixMilliseconds then -- inferred equivalent call
				v = toEnvelope(item, sentAtUnixMilliseconds)
				dict[item] = v
			end
			result[k] = v
		end
		return result
	end
end

return {
	createProjector = createProjector,
	toMessageEnvelopes = function(p)
		return createProjector()(p)
	end,
	displayNameFromPrefix = displayNameFromPrefix,
}