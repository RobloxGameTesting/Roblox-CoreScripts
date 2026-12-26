local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local Modules = CoreGui.RobloxGui.Modules

local Cryo = require(CorePackages.Packages.Cryo)
local Roact = require(CorePackages.Packages.Roact)
local t = require(CorePackages.Packages.t)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Foundation = require(CorePackages.Packages.Foundation)
local GetTextSize = require(CorePackages.Workspace.Packages.Style).GetTextSize
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local FFlagFontFaceAX = require(CorePackages.Workspace.Packages.SharedFlags).FFlagFontFaceAX
local AvatarExperienceDeps = require(CorePackages.Packages.AvatarExperienceDeps)

local RoactFitComponents = AvatarExperienceDeps.RoactFitComponents
local FitTextLabel = RoactFitComponents.FitTextLabel
local withStyle = UIBlox.Style.withStyle

local ListEntry = Roact.PureComponent:extend("ListEntry")

ListEntry.validateProps = t.strictInterface({
	text = t.string,
	hasBullet = t.boolean,
	layoutOrder = t.integer,
	positionChangedCallback = t.optional(t.callback),

	NextSelectionLeft = t.optional(t.table),
	NextSelectionRight = t.optional(t.table),
	NextSelectionUp = t.optional(t.table),
	NextSelectionDown = t.optional(t.table),
	forwardRef = t.optional(t.table),
})

function ListEntry:render()
	return withStyle(function(props)
		local font = props.Font
		local theme = props.Theme

		local captionBodyFont = font.CaptionBody.Font
		local textSize = font.BaseSize * font.CaptionBody.RelativeSize

		local x = GetTextSize("• ", textSize, props.Tokens.Typography.BodySmall.Font, Vector2.new(10000, 10000)).X
		local forwardRef = self.props.forwardRef

		return Roact.createElement(RoactFitComponents.FitFrameVertical, {
			width = UDim.new(1, 0),

			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Top,

			BackgroundTransparency = 1,
			LayoutOrder = self.props.layoutOrder,

			[Roact.Change.AbsolutePosition] = self.props.positionChangedCallback,

			NextSelectionLeft = self.props.NextSelectionLeft,
			NextSelectionRight = self.props.NextSelectionRight,
			NextSelectionUp = self.props.NextSelectionUp,
			NextSelectionDown = self.props.NextSelectionDown,
			[Roact.Ref] = forwardRef,
		}, {
			Bullet = self.props.hasBullet and Roact.createElement("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(x, textSize),
				Text = "• ",
				FontFace = normalizeFontFace(props.Tokens.Typography.BodySmall.Font),
				TextSize = textSize,
				TextColor3 = theme.TextDefault.Color,
				TextTransparency = theme.TextDefault.Transparency,
				TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = 1,
			}),

			Text = Roact.createElement(FitTextLabel, {
				width = UDim.new(1, self.props.hasBullet and -x or 0),
				BackgroundTransparency = 1,

				Text = self.props.text,
				Font = if FFlagFontFaceAX
					then normalizeFontFace(props.Tokens.Typography.BodySmall.Font)
					else captionBodyFont,

				TextSize = textSize,
				TextColor3 = theme.TextDefault.Color,
				TextTransparency = theme.TextDefault.Transparency,
				TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = 2,
			}),
		})
	end)
end

return Roact.forwardRef(function(p, forwardRef)
	return Roact.createElement(
		ListEntry,
		Cryo.Dictionary.join(p, { forwardRef = forwardRef })
	)
end)