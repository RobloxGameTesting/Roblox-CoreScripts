local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent
local core = parent4.Core

local Roact = require(parent5.Roact)
local t = require(parent5.t)
local Cryo = require(parent5.Cryo)

local FitFrame = require(parent5.FitFrame)
local FitFrameOnAxis = FitFrame.FitFrameOnAxis

local GenericTextLabel = require(parent4.Core.Text.GenericTextLabel.GenericTextLabel)
local withStyle = require(parent4.Core.Style.withStyle)
local Images = require(parent3.ImageSet.Images)
local ImageSetComponent = require(core.ImageSet.ImageSetComponent)
local useCursor = require(parent4.App.SelectionCursor.useCursor)

local udim = UDim.new(0, 8)

local AlertTitle = Roact.PureComponent:extend("AlertTitle")

AlertTitle.validateProps = t.strictInterface({
	layoutOrder = t.optional(t.number),
	margin = t.optional(t.table),
	maxWidth = t.optional(t.number),
	minWidth = t.optional(t.number),
	screenSize = t.Vector2,
	title = t.string,
	titlePadding = t.optional(t.number),
	titleContent = t.optional(t.callback),
	onCloseClicked = t.optional(t.callback),

	closeCursor = t.optional(t.table),
})

AlertTitle.defaultProps = {
	margin = { top = 0, bottom = 24, left = 24, right = 24 },
	maxWidth = 400,
	minWidth = 272,
	titlePadding = 12,
}

function AlertTitle:render()
	local x = math.clamp(
		self.props.screenSize.X - self.props.margin.left - self.props.margin.right,
		self.props.minWidth,
		self.props.maxWidth
	)

	local x2 = x - self.props.margin.left - self.props.margin.right

	return withStyle(function(p)
		local theme = p.Theme

		local headingSmall = p.Tokens.Typography.HeadingSmall
		local fontSize = headingSmall.FontSize

		return Roact.createElement(FitFrameOnAxis, {
			BackgroundTransparency = 1,
			contentPadding = UDim.new(0, 8),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			LayoutOrder = self.props.layoutOrder,
			margin = {
				top = 12,
				bottom = 0,
				left = 0,
				right = 0,
			},
			minimumSize = UDim2.new(1, 0, 0, 0),
		}, {
			TitleContent = self.props.titleContent and Roact.createElement(FitFrameOnAxis, {
				BackgroundTransparency = 1,
				LayoutOrder = 0,
				minimumSize = UDim2.new(1, 0, 0, 0),
			}, { Content = self.props.titleContent() }),
			TitleArea = Roact.createElement(FitFrameOnAxis, {
				BackgroundTransparency = 1,
				contentPadding = UDim.new(0, 12),
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				LayoutOrder = 1,
				minimumSize = UDim2.new(1, 0, 0, 0),
			}, {
				Title = if self.props.onCloseClicked
					then Roact.createElement("Frame", {
						BackgroundTransparency = 1,
						LayoutOrder = 1,
						Size = UDim2.new(1, 0, 0, fontSize),
					}, {
						CloseButton = Roact.createElement(ImageSetComponent.Button, {
							BackgroundTransparency = 1,
							Size = UDim2.new(0, 36, 0, 36),
							Image = Images["icons/navigation/close"],
							ImageColor3 = theme.IconEmphasis.Color,
							ImageTransparency = theme.IconEmphasis.Transparency,
							AnchorPoint = Vector2.new(0, 0.5),
							Position = UDim2.new(0, 0, 0.5, 0),
							[Roact.Event.Activated] = self.props.onCloseClicked,

							SelectionImageObject = self.props.closeCursor,
						}),
						TitleText = Roact.createElement(GenericTextLabel, {
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.new(0.5, 0, 0.5, 0),
							colorStyle = theme.TextEmphasis,
							fontStyle = headingSmall,
							Size = UDim2.new(1, -(2 * (36 + self.props.titlePadding)), 0, fontSize * 2),
							LayoutOrder = 1,
							Text = self.props.title,
							TextSize = fontSize,
							TextTruncate = Enum.TextTruncate.AtEnd,
						}),
					})
					else Roact.createElement(GenericTextLabel, {
						colorStyle = theme.TextEmphasis,
						fontStyle = headingSmall,
						maxSize = Vector2.new(x2, fontSize * 2),
						LayoutOrder = 1,
						Text = self.props.title,
						TextSize = fontSize,
						TextTruncate = Enum.TextTruncate.AtEnd,
					}),
				Underline = Roact.createElement("Frame", {
					BorderSizePixel = 0,
					BackgroundColor3 = theme.Divider.Color,
					BackgroundTransparency = theme.Divider.Transparency,
					LayoutOrder = 2,
					Size = UDim2.new(1, 0, 0, 1),
				}),
			}),
		})
	end)
end

local function AlertTitleFunctionalWrapper(props)
	local closeCursor = useCursor(udim)
	return Roact.createElement(
		AlertTitle,
		Cryo.Dictionary.join(props, { closeCursor = closeCursor })
	)
end

return AlertTitleFunctionalWrapper