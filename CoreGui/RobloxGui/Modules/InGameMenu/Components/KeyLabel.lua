local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")
local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local UIBlox = InGameMenuDependencies.UIBlox
local t = InGameMenuDependencies.t

local withStyle = UIBlox.Core.Style.withStyle

local Package = script.Parent.Parent

local Assets = require(Package.Resources.Assets)

local GlobalConfig = require(Package.GlobalConfig)

local ThemedTextLabel = require(Package.Components.ThemedTextLabel)

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local byInput = {
	[Enum.KeyCode.Escape] = { text = "ESC", fontKey = "Footer", width = 36 },
	[Enum.KeyCode.Space] = { text = "Space", width = 92 },
	[Enum.KeyCode.LeftShift] = { text = "Shift", width = 66, alignment = Enum.TextXAlignment.Left },
	[Enum.KeyCode.LeftControl] = { text = "Ctrl", width = 66, alignment = Enum.TextXAlignment.Left },

	[Enum.KeyCode.LeftSuper] = { text = "Command" },
	[Enum.KeyCode.LeftMeta] = { text = "fn" },
	[Enum.KeyCode.LeftAlt] = { text = "Opt" },

	[Enum.KeyCode.Tilde] = { text = "~", fontKey = "CaptionHeader" },

	[Enum.KeyCode.F10] = { fontKey = "CaptionHeader", width = 36 },
	[Enum.KeyCode.F11] = { fontKey = "CaptionHeader", width = 36 },

	[Enum.KeyCode.Up] = { image = Assets.Images.UpArrow },
	[Enum.KeyCode.Down] = { image = Assets.Images.DownArrow },
	[Enum.KeyCode.Left] = { image = Assets.Images.LeftArrow },
	[Enum.KeyCode.Right] = { image = Assets.Images.RightArrow },
}

local strictInterface = t.strictInterface({
	input = t.enum(Enum.KeyCode),

	borderThemeKey = t.optional(t.string),

	textThemeKey = t.optional(t.string),

	AnchorPoint = t.optional(t.Vector2),
	Position = t.optional(t.UDim2),
	LayoutOrder = t.optional(t.integer),
	ZIndex = t.optional(t.integer),
})

local function getLabelWidthAndContent(input, p, themeKey)
	local entry = byInput[input]

	if entry and entry.image then
		local element = Roact.createElement(ImageSetLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = entry.image,
			ImageColor3 = p.Theme.IconEmphasis.Color,
			ImageTransparency = p.Theme.IconEmphasis.Transparency,
			Position = UDim2.new(0.5, 0, 0.5, -1),
			Size = UDim2.new(0, 16, 0, 16),
		})

		return 36, element
	end
	local alignment

	local str = UserInputService:GetStringForKeyCode(input)

	local text
	if entry and entry.text then
		text = entry.text
	elseif str and str ~= "" then
		text = str
	else
		text = input.Name
	end

	local flag = text:len() < 3

	local fontKey
	if entry and entry.fontKey then
		fontKey = entry.fontKey
	else
		fontKey = flag and "CaptionHeader" or "Footer"
	end

	local v

	if entry and entry.width then
		v = entry.width
	elseif flag then
		v = 36
	else
		local entry2 = p.Font[fontKey]

		local fontSize = entry2.RelativeSize * p.Font.BaseSize
		local font = entry2.Font

		local x = TextService:GetTextSize(text, fontSize, font, Vector2.new(math.huge, 36)).X

		v = x + 28
	end

	if entry and entry.alignment then
		alignment = entry.alignment
	end

	local element = Roact.createElement(ThemedTextLabel, {
		fontKey = fontKey,
		themeKey = themeKey or "TextEmphasis",
		Text = text,
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0, 0, 0, -1),
		TextXAlignment = alignment,
	})

	return v, element, alignment
end

local function KeyLabel(props)
	if GlobalConfig.propValidation then
		assert(strictInterface(props))
	end

	return withStyle(function(p)
		local entry = p.Theme[props.borderThemeKey or "UIEmphasis"]

		local labelWidthAndContent, labelContent, v = getLabelWidthAndContent(props.input, p, props.textThemeKey)

		local offset
		if v then
			offset = 9
		end

		return Roact.createElement(ImageSetLabel, {
			BackgroundTransparency = 1,

			ImageTransparency = entry.Transparency,
			ImageColor3 = entry.Color,

			Image = Assets.Images.KeyBorder,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(Vector2.new(9, 7), Vector2.new(26, 26)),

			Size = UDim2.new(0, labelWidthAndContent, 0, 36),
			Position = props.Position,
			AnchorPoint = props.AnchorPoint,

			LayoutOrder = props.LayoutOrder,
			ZIndex = props.ZIndex,
		}, {
			Padding = offset and Roact.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, offset),
				PaddingRight = UDim.new(0, offset),
			}),
			LabelContent = labelContent,
		})
	end)
end

return KeyLabel