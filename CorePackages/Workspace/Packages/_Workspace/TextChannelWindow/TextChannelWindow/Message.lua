local Package = script.Parent.Parent
local ChatUIPrimitives = require(Package.ChatUIPrimitives)
local IdentityRoleTypes = require(script.Parent.PlayerRoles.IdentityRoleTypes)

local _ = {
	Pending = "pending",
	Failed = "failed",
}

local HttpService = game:GetService("HttpService")
local getFFlagExpChatProtectedChatInternalAPIs = require(Package.SharedFlags).getFFlagExpChatProtectedChatInternalAPIs
local getTextAndTranslation = require(script.Parent.getTextAndTranslation)
local FFlagExpChatTCWMessageList = require(script.Parent.Flags.FFlagExpChatTCWMessageList)
local FFlagExpChatMessageListFinishIntervals = ChatUIPrimitives.Flags.FFlagExpChatMessageListFinishIntervals
local getPlayerRoles = require(script.Parent.PlayerRoles.getPlayerRoles)
local FFlagExpChatTextChannelWindowPlayerRoles = require(Package.SharedFlags).FFlagExpChatTextChannelWindowPlayerRoles

local FFlagDebugExpChatTextChannelWindowStressPlayerRoles = require(script.Parent.Flags.FFlagDebugExpChatTextChannelWindowStressPlayerRoles)

local FFlagDebugExpChatTextChannelWindowReferencePlayerRoles = require(script.Parent.Flags.FFlagDebugExpChatTextChannelWindowReferencePlayerRoles)
local PlayerRolesStressTest = require(script.Parent.PlayerRoles.PlayerRolesStressTest)

local function createSystemMessage(content: string, messageId: string?)
	return {
		messageId = messageId or HttpService:GenerateGUID(false),
		messageType = "system-roblox",
		content = content,
		timestamp = DateTime.now(),
	}
end

local function createExperienceSystemMessage(content: string, messageId: string?, iconName: string?)
	return {
		messageId = messageId or HttpService:GenerateGUID(false),
		messageType = "system-experience",
		content = content,
		iconName = iconName,
		timestamp = DateTime.now(),
	}
end

local function isRobloxSystemMetadata(metadata: string?): boolean -- 1 equivalent call inferred from this helper
	return metadata ~= nil and string.sub(metadata, 1, 7) == "Roblox."
end

local function createSystemMessageFromTextChatMessage(textChatMessageInstance)
	local content
	if getFFlagExpChatProtectedChatInternalAPIs() then
		content = textChatMessageInstance.TextInternal
	else
		content = textChatMessageInstance.Text
	end

	if
		FFlagExpChatTCWMessageList
		and FFlagExpChatMessageListFinishIntervals
		and not isRobloxSystemMetadata(textChatMessageInstance.Metadata) -- inferred equivalent call
	then
		return {
			messageId = textChatMessageInstance.MessageId,
			messageType = "system-experience",
			content = content,
			timestamp = textChatMessageInstance.Timestamp,
			textChatMessageInstance = textChatMessageInstance,
		}
	end
	return {
		messageId = textChatMessageInstance.MessageId,
		messageType = "system-roblox",
		content = content,
		timestamp = textChatMessageInstance.Timestamp,
		textChatMessageInstance = textChatMessageInstance,
	}
end

local function createUserMessage(data)
	return {
		messageType = "user",
		messageId = data.messageId,
		senderUserId = data.senderUserId,
		content = data.content,
		prefixText = data.prefixText,
		timestamp = data.timestamp,
		isOutgoing = data.isOutgoing,
		status = data.status,
		wasRewritten = data.wasRewritten,
		originalText = data.originalText,
		translation = data.translation,
		textChatMessageInstance = data.textChatMessageInstance,
		presetId = data.presetId,
		roles = if FFlagExpChatTextChannelWindowPlayerRoles then data.roles else nil,
	}
end

local function createUserMessageFromTextChatMessage(textChatMessageInstance, userId: string)
	local textSource = textChatMessageInstance.TextSource

	local textAndTranslation, translation = getTextAndTranslation(textChatMessageInstance)
	local roles
	if FFlagExpChatTextChannelWindowPlayerRoles then
		local playerRoles = getPlayerRoles(textChatMessageInstance)
		roles = if #playerRoles > 0 then playerRoles else nil
	end
	local prefixText
	if getFFlagExpChatProtectedChatInternalAPIs() then
		prefixText = textChatMessageInstance.PrefixTextInternal
	else
		prefixText = textChatMessageInstance.PrefixText
	end
	local isOutgoing = tostring(textSource.UserId) == userId

	if
		FFlagExpChatTextChannelWindowPlayerRoles
		and FFlagDebugExpChatTextChannelWindowReferencePlayerRoles
		and isOutgoing
	then
		roles = PlayerRolesStressTest.getReferenceRoles()
	elseif
		FFlagExpChatTextChannelWindowPlayerRoles
		and FFlagDebugExpChatTextChannelWindowStressPlayerRoles
		and isOutgoing
	then
		prefixText = PlayerRolesStressTest.formatPrefix(prefixText)
		roles = PlayerRolesStressTest.getRoles()
	end
	return createUserMessage({
		messageId = textChatMessageInstance.MessageId,
		senderUserId = tostring(textSource.UserId),
		prefixText = prefixText,
		content = textAndTranslation,
		translation = translation,
		wasRewritten = if textChatMessageInstance.WasRewritten then true else nil,
		originalText = if textChatMessageInstance.WasRewritten then textChatMessageInstance.OriginalText else nil,
		timestamp = textChatMessageInstance.Timestamp,
		isOutgoing = isOutgoing,
		status = nil,
		textChatMessageInstance = textChatMessageInstance,
		presetId = if game:GetEngineFeature("TextChatPresetsEnabled") then textChatMessageInstance.PresetId else nil,
		roles = roles,
	})
end

local function markHistorical(p)
	local clone = table.clone(p)
	clone.isHistorical = true
	return clone
end

return {
	markHistorical = markHistorical,
	createSystemMessage = createSystemMessage,
	createExperienceSystemMessage = createExperienceSystemMessage,
	createSystemMessageFromTextChatMessage = createSystemMessageFromTextChatMessage,
	createUserMessage = createUserMessage,
	createUserMessageFromTextChatMessage = createUserMessageFromTextChatMessage,
}