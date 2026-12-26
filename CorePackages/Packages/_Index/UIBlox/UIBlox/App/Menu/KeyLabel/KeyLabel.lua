local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent
local Foundation = require(parent5.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local React = require(parent5.React)
local LuauPolyfill = require(parent5.LuauPolyfill)

local Types = require(parent.Types)
local Constants = require(parent.Constants)
local Utilities = require(parent.Utilities)
local useStyle = require(parent4.Core.Style.useStyle)
local GetFontFromFontStyle = require(parent4.Core.Text.GetFontFromFontStyle)
local Images = require(parent3.ImageSet.Images)
local Label = require(parent4.Core.ImageSet.ImageSetComponent).Label

local function KeyLabel(props)
	local style = useStyle()

	local entry = style.Theme[props.iconThemeKey or Constants.DEFAULT_ICON_THEME]
	local keyCodeContent = Utilities.getKeyCodeContent(props.keyCode)
	local width = Utilities.getWidthFromContent(keyCodeContent, style.Font)

	local v = {
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		LayoutOrder = props.LayoutOrder,
		ZIndex = props.ZIndex,
		[React.Change.AbsoluteSize] = props[React.Change.AbsoluteSize],
		Size = UDim2.fromOffset(width, Constants.HEIGHT),
	}

	if keyCodeContent.inputType == "keyboard" then
		local entry2 = style.Theme[props.textThemeKey or Constants.DEFAULT_TEXT_THEME]
		local font = style.Font
		local baseSize = font.BaseSize

		local captionHeader = font.CaptionHeader
		local textSize = baseSize * captionHeader.RelativeSize

		local content = ""
		local icon
		if type(keyCodeContent.content) == "string" then
			content = keyCodeContent.content
		else
			local vector = keyCodeContent.content.ImageRectSize / Images.ImagesResolutionScale
			icon = React.createElement(Label, {
				Image = keyCodeContent.content,
				ImageColor3 = entry2.Color,
				ImageTransparency = entry2.Transparency,
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(vector.X, vector.Y),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
			})
		end

		return React.createElement(
			Label,
			LuauPolyfill.Object.assign(v, {
				BackgroundTransparency = 1,

				ImageTransparency = entry.Transparency,
				ImageColor3 = entry.Color,
				Image = Images["icons/controls/keys/key_single"],

				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(Vector2.new(10, 9), Vector2.new(25, 25)),
			}),
			{
				LabelContent = React.createElement("TextLabel", {
					Text = content,
					BackgroundTransparency = 1,
					TextColor3 = entry2.Color,
					TextTransparency = entry2.Transparency,
					TextXAlignment = Enum.TextXAlignment.Center,
					TextYAlignment = Enum.TextYAlignment.Center,
					TextSize = textSize,
					FontFace = normalizeFontFace(GetFontFromFontStyle(captionHeader)),
					RichText = false,
					Position = UDim2.fromOffset(0, Constants.TEXT_CENTER_OFFSET),
					Size = UDim2.fromScale(1, 1),
				}, { Icon = icon }),
			}
		)
	elseif keyCodeContent.inputType == "gamepad" then
		return React.createElement(
			Label,
			LuauPolyfill.Object.assign(v, {
				Image = keyCodeContent.content,
				ImageColor3 = entry.Color,
				ImageTransparency = entry.Transparency,
				BackgroundTransparency = 1,
			})
		)
	end
	assert(false, string.format('Unreachable: Invalid inputType value: "%s"', keyCodeContent.inputType))
end

return KeyLabel