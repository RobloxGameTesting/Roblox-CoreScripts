local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local React = require(parent4.React)
local Foundation = require(parent4.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local EnumEmoji = require(parent.Enum.Emoji)
local constants = require(parent.constants)

local function getEmojiString(emoji: string) -- 1 equivalent call inferred from this helper
	if EnumEmoji.isEnumValue(emoji) then
		local rawValue = emoji.rawValue()
		return constants[rawValue]
	end
	return ""
end

local function Emoji(props)
	return React.createElement(props.onActivated and "TextButton" or "TextLabel", {
		Size = UDim2.fromScale(0, 1),
		Text = getEmojiString(props.emoji), -- inferred equivalent call
		TextColor3 = Color3.fromHex("#fff"),
		AutomaticSize = Enum.AutomaticSize.X,
		FontFace = normalizeFontFace(props.textFont),
		TextSize = props.textSize,
		Position = props.Position,
		BackgroundTransparency = 1,
		[React.Event.Activated] = props.onActivated,
	})
end

return Emoji