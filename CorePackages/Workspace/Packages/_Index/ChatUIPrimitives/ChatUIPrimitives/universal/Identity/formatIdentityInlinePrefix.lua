local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local Foundation = require(parent.Foundation)

local escapeRichText = require(ChatUIPrimitives.Utils.escapeRichText)
local formatInlineIcon = require(ChatUIPrimitives.Utils.formatInlineIcon)
local Types = require(script.Parent.Parent.Types)

local CircleI = Foundation.Enums.IconName.CircleI

local function avatarSpacer(size: number) -- 1 equivalent call inferred from this helper
	return formatInlineIcon(CircleI, { size = tostring(size), transparency = "1" }) .. " "
end

local function colorAttribute(color: Color3): string -- 3 equivalent calls inferred from this helper
	return `#{color:ToHex()}`
end

local function colored(text: string, displayColor: Color3?): string -- 3 equivalent calls inferred from this helper
	if displayColor == nil then
		return text
	end
	return `<font color="{colorAttribute(displayColor)}">{text}</font>` -- inferred equivalent call
end

local function invisiblePadding(fontSize: number): string -- 1 equivalent call inferred from this helper
	return `<font size="{fontSize}" transparency="1">_</font>`
end

local function roleBadge(role, p): string
	local invisiblePadding2 = invisiblePadding(p.fontSize) -- inferred equivalent call
	local text = `<font size="{p.fontSize}" color="{colorAttribute(p.getTextColor(role.color))}">` -- inferred equivalent call
		.. `{escapeRichText(role.displayText)}</font>`
	return `<mark color="{colorAttribute(role.color)}" transparency="0">{invisiblePadding2}{text}{invisiblePadding2}</mark>` -- inferred equivalent call
end

local function formatIdentityInlinePrefix(data, size: number?, p): string
	if data == nil then
		return ""
	end
	local v = if size ~= nil then avatarSpacer(size) else "" -- inferred equivalent call
	local escapedRichText = escapeRichText(data.displayName)
	local roles = if p ~= nil and data.roles ~= nil then data.roles else {}

	if #roles == 0 then
		return `{v}{colored(`{escapedRichText}:`, data.displayColor)} ` -- inferred equivalent call
	end

	local list = {}
	for _, role in roles do
		table.insert(list, roleBadge(role, p))
	end

	return `{v}{colored(escapedRichText, data.displayColor)} {table.concat(list, " ")}{colored(":", data.displayColor)} ` -- inferred equivalent call
end

return formatIdentityInlinePrefix