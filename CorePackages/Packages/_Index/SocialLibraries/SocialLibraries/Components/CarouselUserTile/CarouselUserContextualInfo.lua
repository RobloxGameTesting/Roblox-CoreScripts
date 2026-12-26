local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)
local Roact = dependencies.Roact
local llama = dependencies.llama

local UIBlox = dependencies.UIBlox
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local Style = UIBlox.Style
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Images = UIBlox.App.ImageSet.Images
local IconSize = UIBlox.App.Constant.IconSize

local StyleTypes = require(script.Parent.StyleTypes)
local Constants = require(script.Parent.Constants)

local v = {
	maxNumberOfLines = Constants.LINES_MAX,
	lineWidth = Constants.TILE_SIZE,
}

local function CarouselUserContextualInfo(p)
	local joined = llama.Dictionary.join(v, p)
	local icon = joined.icon
	local label = joined.label

	return Style.withStyle(function(p)
		local theme = p.Theme
		local font = p.Font
		local labelFont = label.font or font.CaptionBody
		local text = label.text

		return Roact.createElement("Frame", {
			LayoutOrder = joined.layoutOrder,
			BackgroundTransparency = 1,
		}, {
			UIListLayout = Roact.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 2),
			}),
			IconFrame = if icon and icon.path
				then Roact.createElement("Frame", {
					Size = UDim2.fromOffset(IconSize.Small, IconSize.Small),
					BackgroundTransparency = 1,
				}, {
					layout = Roact.createElement("UIListLayout", {
						VerticalAlignment = Enum.VerticalAlignment.Top,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
					}),
					ImageLabel = Roact.createElement(ImageSetLabel, {
						LayoutOrder = 1,
						BackgroundTransparency = 1,
						Image = Images[icon.path],
						ImageColor3 = icon.color or theme.IconDefault.Color,
						ImageTransparency = icon.transparency or theme.IconDefault.Transparency,
						Size = icon.size or UDim2.fromOffset(IconSize.Small, IconSize.Small),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
					}),
				})
				else nil,
			ContextualText = if text
				then Roact.createElement(StyledTextLabel, {
					layoutOrder = 2,
					size = UDim2.fromOffset(
						icon and joined.lineWidth - (IconSize.Small + 2) or joined.lineWidth,
						font.BaseSize * labelFont.RelativeSize * joined.maxNumberOfLines
					),
					lineHeight = 1,
					text = text,
					textXAlignment = Enum.TextXAlignment.Left,
					textYAlignment = Enum.TextYAlignment.Top,
					textTruncate = Enum.TextTruncate.AtEnd,
					fontStyle = labelFont,
					colorStyle = label.colorStyle or theme.SecondaryContent,
					fluidSizing = false,
					richText = false,
				})
				else nil,
		})
	end)
end

return CarouselUserContextualInfo