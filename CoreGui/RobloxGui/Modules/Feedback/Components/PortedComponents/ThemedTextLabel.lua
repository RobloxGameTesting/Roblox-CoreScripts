local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local Cryo = InGameMenuDependencies.Cryo
local UIBlox = require(CorePackages.Packages.UIBlox)
local Foundation = require(CorePackages.Packages.Foundation)
local t = InGameMenuDependencies.t

local withStyle = UIBlox.Core.Style.withStyle
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local parent = script.Parent.Parent.Parent
local GlobalConfig = require(parent.GlobalConfig)

local dict = {
	Title = "HeadingLarge",
	Header1 = "HeadingSmall",
	Header2 = "TitleLarge",
	SubHeader1 = "TitleLarge",
	Body = "BodyLarge",
	CaptionHeader = "CaptionMedium",
	CaptionSubHeader = "CaptionMedium",
	CaptionBody = "BodySmall",
	Footer = "CaptionSmall",
}

local strictInterface = t.strictInterface({
	themeKey = t.optional(t.string),
	fontKey = t.optional(t.string),
	AnchorPoint = t.optional(t.Vector2),
	LayoutOrder = t.optional(t.integer),
	Position = t.optional(t.UDim2),
	Size = t.optional(t.UDim2),
	Text = t.string,
	TextColor3 = t.optional(t.Color3),
	TextTransparency = t.optional(t.numberConstrained(0, 1)),
	TextWrapped = t.optional(t.boolean),
	TextXAlignment = t.optional(t.enum(Enum.TextXAlignment)),
	TextYAlignment = t.optional(t.enum(Enum.TextYAlignment)),
	TextTruncate = t.optional(t.enum(Enum.TextTruncate)),
	Visible = t.optional(t.boolean),
	ZIndex = t.optional(t.integer),
	AutomaticSize = t.optional(t.enum(Enum.AutomaticSize)),
	[Roact.Children] = t.optional(t.table),
})

local function ThemedTextLabel(options)
	if GlobalConfig.propValidation then
		assert(strictInterface(options))
	end
	return withStyle(function(props)
		local entry = props.Theme[options.themeKey or "TextDefault"]
		local entry2 = props.Font[options.fontKey or "Body"]

		local joined = Cryo.Dictionary.join(
			{
				TextColor3 = entry.Color,
				TextTransparency = entry.Transparency,
			},
			options,
			{
				fontKey = Cryo.None,
				themeKey = Cryo.None,
				BackgroundTransparency = 1,
				Font = Cryo.None,
				FontFace = normalizeFontFace(
					props.Tokens.Typography[dict[options.fontKey or "Body"]].Font
				),
				TextSize = entry2.RelativeSize * props.Font.BaseSize,
			}
		)

		return Roact.createElement("TextLabel", joined)
	end)
end

return ThemedTextLabel