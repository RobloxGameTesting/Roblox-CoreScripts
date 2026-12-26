local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)

local InputPlatform = require(Foundation.Enums.InputPlatform)

local v = {
	ButtonA = "PsX",
	ButtonB = "PsCircle",
	ButtonX = "PsSquare",
	ButtonY = "PsTriagle",
	ButtonL1 = "PsL1",
	ButtonL2 = "PsL2",
	ButtonL3 = "PsL3",
	ButtonR1 = "PsR1",
	ButtonR2 = "PsR2",
	ButtonR3 = "PsR3",
	Thumbstick1 = "PsStickLeft",
	Thumbstick2 = "PsStickRight",
	DPadDown = "PsDpadDown",
	DPadUp = "PsDpadUp",
	DPadLeft = "PsDpadLeft",
	DPadRight = "PsDpadRight",
	ButtonDown = "PsDpadDown",
	ButtonUp = "PsDpadUp",
	ButtonLeft = "PsDpadLeft",
	ButtonRight = "PsDpadRight",
}

local function merge(p, items) -- 2 equivalent calls inferred from this helper
	local clone = table.clone(p)
	for k, item in items do
		clone[k] = item
	end
	return clone
end

local iconKeysByPlatform = {
	[InputPlatform.PS4] = merge(v, { -- inferred equivalent call
		ButtonStart = "Ps4Options",
		ButtonSelect = "Ps4Share",
		ButtonBack = "Ps4Share",
	}),
	[InputPlatform.PS5] = merge(v, { -- inferred equivalent call
		ButtonStart = "Ps5Options",
		ButtonSelect = "Ps5Share",
		ButtonBack = "Ps5Share",
	}),
	[InputPlatform.Xbox] = {
		ButtonA = "XboxA",
		ButtonB = "XboxB",
		ButtonX = "XboxX",
		ButtonY = "XboxY",
		ButtonL1 = "XboxLb",
		ButtonL2 = "XboxLt",
		ButtonL3 = "XboxStickLeft",
		ButtonR1 = "XboxRb",
		ButtonR2 = "XboxRt",
		ButtonR3 = "XboxStickRight",
		ButtonStart = "XboxMenu",
		ButtonSelect = "XboxView",
		ButtonBack = "XboxView",
		Thumbstick1 = "XboxStickLeftDirectional",
		Thumbstick2 = "XboxStickRightDirectional",
		DPadDown = "XboxDpadDown",
		DPadUp = "XboxDpadUp",
		DPadLeft = "XboxDpadLeft",
		DPadRight = "XboxDpadRight",
		ButtonDown = "XboxDpadDown",
		ButtonUp = "XboxDpadUp",
		ButtonLeft = "XboxDpadLeft",
		ButtonRight = "XboxDpadRight",
	},
	[InputPlatform.Default] = {
		Backspace = "KeyBackspace",
		CapsLock = "KeyCapsLock",
		Escape = "SquareTextEsc",
		Return = "KeyReturn",
		KeypadEnter = "KeyReturn",
		Space = "KeySpace",
		Tab = "KeyTab",

		Down = "KeyArrowDown",
		Left = "KeyArrowLeft",
		Right = "KeyArrowRight",
		Up = "KeyArrowUp",

		LeftAlt = "KeyAlt",
		RightAlt = "KeyAlt",
		LeftControl = "KeyControl",
		RightControl = "KeyControl",
		LeftMeta = "KeyCommand",
		RightMeta = "KeyCommand",
		LeftSuper = "KeyCommand",
		RightSuper = "KeyCommand",
		LeftShift = "KeyShift",
		RightShift = "KeyShift",

		Asterisk = "KeyAsterisk",
		KeypadMultiply = "KeyAsterisk",
		Backquote = "KeyGraveAccent",
		Caret = "KeyCaret",
		Comma = "KeyComma",
		Period = "KeyPeriod",
		KeypadPeriod = "KeyPeriod",
		Quote = "KeyApostrophe",

		MouseLeftButton = "MouseButtonLeft",
		MouseMiddleButton = "MouseButtonCenter",
		MouseRightButton = "MouseButtonRight",
		MouseWheel = "MouseScrollwheel",
	},
}

local function resolveIconAsset(key: string) -- 1 equivalent call inferred from this helper
	local entry = BuilderIcons.Icon[key]
	if typeof(entry) ~= "string" or entry == "" then
		return nil
	end
	return entry
end

local iconAssets = {}
for k, iconKey in iconKeysByPlatform do
	local iconAssets2 = {}
	for k2, v2 in iconKey do
		local iconAsset = resolveIconAsset(v2) -- inferred equivalent call
		if iconAsset then
			iconAssets2[k2] = iconAsset
		end
	end
	iconAssets[k] = iconAssets2
end

local function getFallbackPlatform(key: string) -- 1 equivalent call inferred from this helper
	return if key == InputPlatform.Default then InputPlatform.Xbox else InputPlatform.Default
end

local function getIconForKeyName(key: string, key2: string)
	local entry = iconAssets[key2][key]
	if entry then
		return entry
	end

	return iconAssets[getFallbackPlatform(key2)][key] -- inferred equivalent call
end

return {
	getIconForKeyName = getIconForKeyName,
	iconKeysByPlatform = iconKeysByPlatform,
}