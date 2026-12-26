local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)
local Roact = dependencies.Roact
local UIBlox = dependencies.UIBlox
local Cryo = dependencies.Cryo
local Images = require(script.Parent.Images)
local normalizeFontFace = dependencies.Foundation.Utility.normalizeFontFace

local color = Color3.fromRGB(200, 200, 200)
local rect = Rect.new(7, 8, 7, 8)

local AlertViewTextbox = Roact.PureComponent:extend("AlertViewTextbox")

AlertViewTextbox.defaultProps = {
	LayoutOrder = 0,
	Text = "",
	PlaceholderText = nil,
}

function AlertViewTextbox:render()
	return UIBlox.Style.withStyle(function(p)
		local vector2 = Vector2.new(0, 0)
		local vector2_2 = Vector2.new(0, 0)

		local font = p.Font
		local layoutOrder = self.props.LayoutOrder
		local placeholderText = self.props.PlaceholderText
		local theme = p.Theme

		return Roact.createElement("ImageLabel", {
			ImageRectSize = vector2_2,
			BackgroundTransparency = 1,

			Image = Images.buttonStroke.Image,
			ImageColor3 = theme.UIDefault.Color,
			ImageRectOffset = vector2,
			LayoutOrder = layoutOrder,
			ScaleType = Enum.ScaleType.Slice,
			Size = UDim2.new(1, 0, 0, 30),
			SliceCenter = rect,
		}, {
			Textbox = Roact.createElement("TextBox", {
				BackgroundTransparency = 1,
				ClearTextOnFocus = false,
				FontFace = normalizeFontFace(font.Header2.Font),
				PlaceholderText = placeholderText,
				PlaceholderColor3 = color,
				Position = UDim2.new(0, 6, 0, 0),
				Size = UDim2.new(1, -12, 1, 0),
				Text = self.props.Text,
				TextColor3 = theme.TextDefault.Color,
				TextSize = font.BaseSize * font.CaptionBody.RelativeSize,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,

				[Roact.Change.Text] = function(guiObject)
					if self.props.onTextChanged then
						self.props.onTextChanged(guiObject.Text)
					end
				end,

				[Roact.Ref] = self.props.forwardRef,
			}),
		})
	end)
end

return Roact.forwardRef(function(p, forwardRef)
	return Roact.createElement(
		AlertViewTextbox,
		Cryo.Dictionary.join(p, { forwardRef = forwardRef })
	)
end)