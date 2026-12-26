local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local IconSize = Foundation.Enums.IconSize
local Loading = Foundation.Loading

local React = require(parent.React)
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel

local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Images = UIBlox.App.ImageSet.Images
local useStyle = UIBlox.Core.Style.useStyle

local function ProgressTile(props)
	local frameHeight = props.frameHeight
	local layoutOrder = props.layoutOrder
	local finished = props.finished
	local progressText = props.progressText
	local style = useStyle()

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, frameHeight),
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 12),
		}),

		StatusIcon = if finished
			then React.createElement(ImageSetLabel, {
				Size = UDim2.new(0, frameHeight, 0, frameHeight),
				ScaleType = Enum.ScaleType.Fit,
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				Image = Images["icons/status/success"],
				ImageTransparency = style.Theme.SystemPrimaryDefault.Transparency,
				ImageColor3 = style.Theme.IconEmphasis.Color,
			})
			else React.createElement(Loading, { size = IconSize.Small }),

		TextFrame = React.createElement("Frame", {
			Size = UDim2.new(1, -frameHeight - 12, 0, frameHeight),
			BackgroundTransparency = 1,
			LayoutOrder = 2,
		}, {
			ProgressText = React.createElement(StyledTextLabel, {
				text = progressText,
				fontStyle = style.Font.CaptionBody,
				colorStyle = style.Theme.TextDefault,
				size = UDim2.new(1, 0, 1, 0),
				lineHeight = 1,
				textTruncate = Enum.TextTruncate.AtEnd,
				textXAlignment = Enum.TextXAlignment.Left,
				textYAlignment = Enum.TextYAlignment.Center,
			}),
		}),
	})
end

return ProgressTile