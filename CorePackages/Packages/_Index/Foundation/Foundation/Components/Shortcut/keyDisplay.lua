local Foundation = script:FindFirstAncestor("Foundation")

local UserInputService = require(Foundation.Utility.Wrappers.Services).UserInputService

local InputPlatform = require(Foundation.Enums.InputPlatform)
local getIconForKeyCode = require(Foundation.Utility.getIconForKeyCode)

local enumItemsByName = {}
for _, enumItem in Enum.KeyCode:GetEnumItems() do
	enumItemsByName[enumItem.Name] = enumItem
end

local byName = {
	RightAlt = "LeftAlt",
	RightControl = "LeftControl",
	RightMeta = "LeftMeta",
	RightShift = "LeftShift",
	RightSuper = "LeftSuper",
}

local texts = {
	BackSlash = "\\",
	Backquote = "`",
	Comma = ",",
	Equals = "=",
	LeftBracket = "[",
	Minus = "-",
	PageDown = "Page Down",
	PageUp = "Page Up",
	Period = ".",
	Quote = "'",
	RightBracket = "]",
	Semicolon = ";",
	Slash = "/",

	QuotedDouble = '"',
	Hash = "#",
	Dollar = "$",
	Percent = "%",
	Ampersand = "&",
	LeftParenthesis = "(",
	RightParenthesis = ")",
	Plus = "+",
	LessThan = "<",
	GreaterThan = ">",
	Question = "?",
	At = "@",
	Underscore = "_",
	Colon = ":",
	Pipe = "|",
	LeftCurly = "{",
	RightCurly = "}",
	Tilde = "~",
	Euro = "€",

	MouseLeftButton = "Left mouse button",
	MouseMiddleButton = "Middle mouse button",
	MouseRightButton = "Right mouse button",
	MouseWheel = "Mouse wheel",

	Thumbstick1Up = "Left stick up",
	Thumbstick1Down = "Left stick down",
	Thumbstick1Left = "Left stick left",
	Thumbstick1Right = "Left stick right",
	Thumbstick2Up = "Right stick up",
	Thumbstick2Down = "Right stick down",
	Thumbstick2Left = "Right stick left",
	Thumbstick2Right = "Right stick right",
}

local nameSet = {
	MouseDelta = true,
	MousePosition = true,
	None = true,
	TouchPosition = true,
	TrackpadPan = true,
	TrackpadPinch = true,
	Unknown = true,
}

local function isGamepadKeyCode(modifier): boolean -- 1 equivalent call inferred from this helper
	local name = modifier.Name
	return name:match("^Button") ~= nil or name:match("^DPad") ~= nil or name:match("^Thumbstick") ~= nil
end

local function normalizeModifier(p) -- 1 equivalent call inferred from this helper
	local entry = byName[p.Name]
	if entry == nil then
		return p
	end

	return enumItemsByName[entry] or p
end

local function getStringForKeyCode(modifier) -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return UserInputService:GetStringForKeyCode(modifier)
	end)

	if success and typeof(result) == "string" and result ~= "" then
		return result
	end

	return nil
end

local function isNonDisplayable(p): boolean -- 1 equivalent call inferred from this helper
	return nameSet[p.Name] == true
end

local function resolveKey(p, p2)
	if isNonDisplayable(p) then -- inferred equivalent call
		return nil
	end
	local modifier = normalizeModifier(p) -- inferred equivalent call
	local icon = getIconForKeyCode(modifier, p2)
	if icon then
		if isGamepadKeyCode(modifier) then -- inferred equivalent call
			return { kind = "GamepadIcon", icon = icon }
		end
		return { kind = "Icon", icon = icon }
	end

	local text = texts[modifier.Name]
	if text then
		return { kind = "Text", text = text }
	end

	return { kind = "Text", text = getStringForKeyCode(modifier) or modifier.Name } -- inferred equivalent call
end

return {
	isNonDisplayable = isNonDisplayable,
	resolveKey = resolveKey,
}