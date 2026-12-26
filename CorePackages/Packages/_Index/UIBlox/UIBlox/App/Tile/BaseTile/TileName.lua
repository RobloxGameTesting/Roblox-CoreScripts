local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local t = require(parent5.t)
local Foundation = require(parent5.Foundation)
local withStyle = require(parent4.Core.Style.withStyle)

local Images = require(parent4.App.ImageSet.Images)
local Skeleton = Foundation.Skeleton
local ImageTextLabel = require(parent4.Core.Text.ImageTextLabel.ImageTextLabel)
local EmojiTextLabel = require(parent4.Core.Text.EmojiTextLabel.EmojiTextLabel)
local Emoji = require(parent4.Core.Emoji.Enum.Emoji)
local validateFontInfo = require(parent4.Core.Style.Validator.validateFontInfo)
local validateTypographyInfo = require(parent4.Core.Style.Validator.validateTypographyInfo)

local TileName = Roact.PureComponent:extend("ItemTileName")

TileName.validateProps = t.strictInterface({
	LayoutOrder = t.optional(t.integer),

	maxHeight = t.intersection(t.number, t.numberMin(0)),
	maxWidth = t.intersection(t.number, t.numberMin(0)),

	name = t.optional(t.string),

	titleIcon = t.optional(t.table),

	nameTextColor = t.optional(t.Color3),

	nameTextTransparency = t.optional(t.number),

	richText = t.optional(t.boolean),

	hasVerifiedBadge = t.optional(t.boolean),

	useMaxHeight = t.optional(t.boolean),
	fluidSizing = t.optional(t.boolean),

	titleFontStyle = t.optional(t.union(validateFontInfo, validateTypographyInfo)),

	horizontalAlignment = t.optional(t.enum(Enum.HorizontalAlignment)),
})

function TileName:render()
	local layoutOrder = self.props.LayoutOrder
	local maxHeight = self.props.maxHeight
	local maxWidth = self.props.maxWidth
	local name = self.props.name
	local titleIcon = self.props.titleIcon
	local useMaxHeight = self.props.useMaxHeight
	local fluidSizing = self.props.fluidSizing
	local hasVerifiedBadge = self.props.hasVerifiedBadge
	local richText = self.props.richText
	local center =
		if self.props.horizontalAlignment == Enum.HorizontalAlignment.Center then Enum.TextXAlignment.Center else nil

	return withStyle(function(p)
		local theme = p.Theme
		local font = p.Font

		local titleFontStyle = self.props.titleFontStyle or font.Header2

		local yOffset
		if titleFontStyle.RelativeSize then
			yOffset = font.BaseSize * titleFontStyle.RelativeSize
		else
			yOffset = titleFontStyle.FontSize
		end

		if name ~= nil then
			local vector2 = Vector2.new(maxWidth, maxHeight)

			local colorStyle = {
				Color = self.props.nameTextColor or theme.TextEmphasis.Color,
				Transparency = self.props.nameTextTransparency or theme.TextEmphasis.Transparency,
			}

			if hasVerifiedBadge then
				return Roact.createElement(EmojiTextLabel, {
					RichText = richText,
					maxSize = vector2,
					fluidSizing = fluidSizing,
					emoji = Emoji.Verified,
					fontStyle = titleFontStyle,
					colorStyle = colorStyle,
					Text = name,
					TextTruncate = Enum.TextTruncate.SplitWord,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					LayoutOrder = layoutOrder,
				})
			end

			local vector = titleIcon and titleIcon.ImageRectSize / Images.ImagesResolutionScale or Vector2.new(0, 0)

			return Roact.createElement(ImageTextLabel, {
				imageProps = titleIcon and {
					BackgroundTransparency = 1,
					Image = titleIcon,
					ImageColor3 = theme.IconEmphasis.Color,
					ImageTransparency = theme.IconEmphasis.Transparency,
					Size = UDim2.new(0, vector.X, 0, vector.Y),
					AnchorPoint = Vector2.new(0, 0),
					Position = UDim2.new(0, 0, 0, 0),
				} or nil,

				genericTextLabelProps = {
					fluidSizing = fluidSizing,
					fontStyle = titleFontStyle,
					colorStyle = colorStyle,
					Text = name,
					TextTruncate = Enum.TextTruncate.SplitWord,
					RichText = richText,
					TextXAlignment = center,
				},

				frameProps = {
					BackgroundTransparency = 1,
					LayoutOrder = layoutOrder,
				},

				maxSize = vector2,
				padding = 4,
				useMaxHeight = useMaxHeight,
			})
		end
		return Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder,
			Size = UDim2.new(0, maxWidth, 0, maxHeight),
		}, {
			FirstLine = Roact.createElement(Skeleton, { Size = UDim2.new(1, 0, 0, yOffset) }),

			SecondLine = Roact.createElement(Skeleton, {
				Position = UDim2.fromOffset(0, yOffset + 4),
				Size = UDim2.new(0.4, 0, 0, yOffset),
			}),
		})
	end)
end

return TileName