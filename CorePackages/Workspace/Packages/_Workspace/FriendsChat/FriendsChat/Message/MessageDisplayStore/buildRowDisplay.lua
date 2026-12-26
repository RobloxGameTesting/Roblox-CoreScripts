local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local ChatUIPrimitives = require(parent.ChatUIPrimitives)
local computeNameColor = ChatUIPrimitives.Utils.computeNameColor
local formatInlineIcon = ChatUIPrimitives.Utils.formatInlineIcon
local escapeRichText = ChatUIPrimitives.Utils.escapeRichText

local NameInfo = require(script.Parent.NameInfo)
local classifyMessage = require(script.Parent.classifyMessage)
local rowCopy = require(script.Parent.rowCopy)
local useLocalize = require(script.Parent.Parent.Parent.Utils.useLocalize)

local white = Color3.fromRGB(255, 255, 255)

local function ceilToEven(x: number): number -- 1 equivalent call inferred from this helper
	local v = math.ceil(x)
	if v % 2 == 1 then
		v += 1
	end
	return math.max(0, v)
end

local function getSystemIconAttributes(systemTextSize: number?)
	if systemTextSize == nil then
		return { weight = "600" }
	end
	local size = ceilToEven(systemTextSize * 3 / 4) -- inferred equivalent call
	return { weight = "600", size = tostring(size) }
end

local function makeSystemRow(data)
	local escapedRichText = escapeRichText(data.content)
	local content
	if data.icon ~= nil then
		content = `{formatInlineIcon(data.icon, getSystemIconAttributes(data.systemTextSize))} {escapedRichText}`
	else
		content = escapedRichText
	end

	return {
		content = content,
		skeletonWidth = data.skeletonWidth or "none",
		displayStyle = "system",
	}
end

local function buildReplyHeader(data, data2, p)
	local content = rowCopy.replyLabelText({
		senderUserId = data.senderUserId,
		repliedToUserId = data.repliedToUserId,
		localUserId = data2.localUserId,
		isGroup = data2.isGroup == true,
		namesByUserId = data2.namesByUserId or {},
		localize = p.localize,
	})
	if content == nil then
		return makeSystemRow({ content = "", skeletonWidth = "full" })
	end
	local systemTextSize = p.systemTextSize
	return makeSystemRow({ content = content, icon = rowCopy.REPLY_ICON, systemTextSize = systemTextSize })
end

local function buildHiddenUser(name, userId)
	if NameInfo.isNameLoading(name) then
		return makeSystemRow({ content = "", skeletonWidth = "full" })
	end
	local localize = userId.localize
	return makeSystemRow({
		content = rowCopy.hiddenNoticeText(name.name, localize),

		icon = rowCopy.HIDDEN_ICON,
		systemTextSize = userId.systemTextSize,
	})
end

local function buildUserText(data, name)
	local v = if data.moderated then rowCopy.maskedBody(data) else escapeRichText(data.body)
	if NameInfo.isNameLoading(name) then
		return {
			content = `: {v}`,
			skeletonWidth = "prefix",
			displayStyle = "user",
		}
	end

	local username = name.username
	local color = if username ~= nil and username ~= "" then computeNameColor(username) else white

	return {
		content = string.format(
			'<font color="#%s">%s</font>: %s',
			color:ToHex(),
			escapeRichText(name.name),
			v
		),
		skeletonWidth = "none",
		displayStyle = "user",
	}
end

local function buildRowDisplay(data, data2, p)
	local localize = p.localize
	local systemTextSize = p.systemTextSize
	local namesByUserId = data2.namesByUserId or {}
	if data.kind == "systemMessage" then
		return makeSystemRow({
			content = data.body,
			icon = rowCopy.systemIcon(data.variant),
			systemTextSize = systemTextSize,
		})
	elseif data.kind == "moderationNotice" then
		return makeSystemRow({
			content = rowCopy.moderatedNoticeText(localize),
			icon = rowCopy.MODERATED_ICON,
			systemTextSize = systemTextSize,
		})
	end

	local v

	if data.kind == "hiddenUser" then
		v = buildHiddenUser(namesByUserId[data.senderUserId] or {}, p)
	elseif data.kind == "replyHeader" then
		return buildReplyHeader(data, data2, p)
	else
		v = buildUserText(data, namesByUserId[data.senderUserId] or {})
	end

	return v
end

return buildRowDisplay