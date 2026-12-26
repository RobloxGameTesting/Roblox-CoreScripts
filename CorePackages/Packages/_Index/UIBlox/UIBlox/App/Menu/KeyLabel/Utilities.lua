local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Types = require(parent.Types)
local Constants = require(parent.Constants)
local Fonts = require(parent3.Style.Fonts)
local Images = require(parent3.ImageSet.Images)
local GetTextSize = require(parent4.Core.Text.GetTextSize)
local GetFontFromFontStyle = require(parent4.Core.Text.GetFontFromFontStyle)
local platformIconMap = require(parent2.platformIconMap)

local UserInputService = game:GetService("UserInputService")

local DIRECTIONAL_GAMEPAD_ICONS = platformIconMap.DIRECTIONAL_GAMEPAD_ICONS

local GAMEPAD_ICONS = platformIconMap.GAMEPAD_ICONS

local contents = {
	[Enum.KeyCode.Escape] = "Esc",
	[Enum.KeyCode.Print] = "Prt Sc",
	[Enum.KeyCode.ScrollLock] = "Sc Lock",
	[Enum.KeyCode.Pause] = "Pause",
	[Enum.KeyCode.Insert] = "Ins",
	[Enum.KeyCode.PageUp] = "PgUp",
	[Enum.KeyCode.NumLock] = "Num Lock",
	[Enum.KeyCode.Delete] = "Del",
	[Enum.KeyCode.End] = "End",
	[Enum.KeyCode.PageDown] = "PgDn",
	[Enum.KeyCode.CapsLock] = "Caps",
	[Enum.KeyCode.Return] = "Enter",
	[Enum.KeyCode.LeftShift] = "Shift",
	[Enum.KeyCode.LeftControl] = "Ctrl",
	[Enum.KeyCode.LeftAlt] = "Alt",
	[Enum.KeyCode.Space] = "Space",
	[Enum.KeyCode.LeftMeta] = "Fn",
	[Enum.KeyCode.LeftSuper] = "Cmd",
	[Enum.KeyCode.Tilde] = "~",

	[Enum.KeyCode.Up] = Images["icons/controls/keys/arrowUp"],
	[Enum.KeyCode.Down] = Images["icons/controls/keys/arrowDown"],
	[Enum.KeyCode.Left] = Images["icons/controls/keys/arrowLeft"],
	[Enum.KeyCode.Right] = Images["icons/controls/keys/arrowRight"],
}

local function getKeyCodeContent(data)
	if type(data) == "table" then
		return { inputType = "gamepad", content = DIRECTIONAL_GAMEPAD_ICONS[data.key][data.axis] }
	elseif GAMEPAD_ICONS[data] then
		return {
			inputType = "gamepad",
			content = GAMEPAD_ICONS[data],
		}
	end
	local str = UserInputService:GetStringForKeyCode(data)
	return {
		inputType = "keyboard",
		content = contents[data] or (if str ~= "" then str else data.Name),
	}
end

local function getWidthFromContent(keyCodeContent, p)
	if keyCodeContent.inputType == "keyboard" then
		if type(keyCodeContent.content) == "string" then
			local baseSize = p.BaseSize

			local captionBody = p.CaptionBody
			local product = baseSize * captionBody.RelativeSize

			local font = GetFontFromFontStyle(captionBody)
			local x = GetTextSize(keyCodeContent.content, product, font, Vector2.zero).X
			if x + 2 * Constants.MIN_SIDE_PADDING > Constants.PREFERRED_WIDTH then
				return x + 2 * Constants.SIDE_PADDING
			end
		end
		return Constants.PREFERRED_WIDTH
	end
	if keyCodeContent.inputType == "gamepad" then
		local size
		if typeof(keyCodeContent.content) == "string" then
			size = Constants.DEFAULT_GAMEPAD_ICON_SIZE
		else
			size = keyCodeContent.content.ImageRectSize
		end
		return size.X * Constants.HEIGHT / size.Y
	end
	assert(false, string.format("Unreachable: Invalid inputType value: %q", keyCodeContent.inputType))
end

function getKeyLabelWidth(data, p)
	local keyCodeContent = getKeyCodeContent(data)
	return getWidthFromContent(keyCodeContent, p)
end

return {
	getKeyLabelWidth = getKeyLabelWidth,
	getKeyCodeContent = getKeyCodeContent,
	getWidthFromContent = getWidthFromContent,
}