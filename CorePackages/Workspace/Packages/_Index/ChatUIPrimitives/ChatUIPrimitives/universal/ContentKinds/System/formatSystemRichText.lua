local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")

local escapeRichText = require(ChatUIPrimitives.Utils.escapeRichText)
local formatInlineIcon = require(ChatUIPrimitives.Utils.formatInlineIcon)
local SystemTypes = require(script.Parent.SystemTypes)

local function formatSystemRichText(data)
	if data == nil then
		return ""
	end

	local text = if data.richText == true then data.text else escapeRichText(data.text)
	if data.iconName ~= nil then
		return `{formatInlineIcon(data.iconName, { weight = "600" })} {text}`
	end
	return text
end

return formatSystemRichText