local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local t = require(parent5.t)

local Alert = require(parent.Alert)
local AlertType = require(parent.Enum.AlertType)

local FitFrame = require(parent5.FitFrame)
local FitFrameOnAxis = FitFrame.FitFrameOnAxis

local minWidth = 272
local maxWidth = 400

local GenericTextLabel = require(parent4.Core.Text.GenericTextLabel.GenericTextLabel)
local ImageSetComponent = require(parent4.Core.ImageSet.ImageSetComponent)
local GetTextHeight = require(parent4.Core.Text.GetTextHeight)
local GetFontFromFontStyle = require(parent4.Core.Text.GetFontFromFontStyle)
local withStyle = require(parent4.Core.Style.withStyle)

local ButtonStack = require(parent3.Button.ButtonStack)

local InteractiveAlert = Roact.PureComponent:extend("InteractiveAlert")

InteractiveAlert.validateProps = t.strictInterface({
	anchorPoint = t.optional(t.Vector2),

	position = t.optional(t.UDim2),

	screenSize = t.Vector2,

	onMounted = t.optional(t.callback),

	onAbsoluteSizeChanged = t.optional(t.callback),

	title = t.string,
	titleIcon = t.optional(t.union(t.table, t.string)),

	titleContent = t.optional(t.callback),

	bodyText = t.optional(t.string),

	richText = t.optional(t.boolean),

	middleContent = t.optional(t.callback),

	buttonStackInfo = ButtonStack.validateProps,
	footerText = t.optional(t.string),

	footerContent = t.optional(t.callback),
	onCloseClicked = t.optional(t.callback),

	bottomMargin = t.optional(t.number),

	defaultChildRef = t.optional(t.union(t.table, t.callback)),

	isMiddleContentFocusable = t.optional(t.boolean),

	isFooterContentFocusable = t.optional(t.boolean),

	isRoactGamepadEnabled = t.optional(t.boolean),
})

InteractiveAlert.defaultProps = { bottomMargin = 24 }

function InteractiveAlert:render()
	return withStyle(function(props)
		minWidth = props.Tokens.Size.Size_400 * 17
		maxWidth = props.Tokens.Size.Size_1000 * 10
		local theme = props.Theme
		local font = props.Font
		local font2 = GetFontFromFontStyle(font.Body)

		local textSize = font.BaseSize * font.Body.RelativeSize

		local titleContent = self.props.titleContent
		if self.props.titleIcon then
			titleContent = function()
				return Roact.createElement(FitFrameOnAxis, {
					BackgroundTransparency = 1,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					margin = {
						top = 12,
						bottom = 0,
						left = 0,
						right = 0,
					},
					minimumSize = UDim2.new(1, 0, 0, 0),
				}, {
					Icon = Roact.createElement(ImageSetComponent.Label, {
						BackgroundTransparency = 1,
						Image = self.props.titleIcon,
						ImageColor3 = theme.IconEmphasis.Color,
						ImageTransparency = theme.IconEmphasis.Transparency,
						Size = UDim2.new(0, 48, 0, 48),
					}),
				})
			end
		end

		local x = math.clamp(self.props.screenSize.X - 48, minWidth, maxWidth)
		local v = x - 48

		local footerContent = self.props.footerContent
		if self.props.footerText then
			local textSize2 = font.BaseSize * font.Footer.RelativeSize
			local textHeight = self.props.footerText and GetTextHeight(
				self.props.footerText,
				GetFontFromFontStyle(font.Footer),
				font.BaseSize * font.Footer.RelativeSize,
				v,
				100
			) or 0

			footerContent = function()
				return Roact.createElement(GenericTextLabel, {
					BackgroundTransparency = 1,
					colorStyle = theme.TextDefault,
					fontStyle = font.Footer,
					LayoutOrder = 4,
					Text = self.props.footerText,
					TextSize = textSize2,
					TextXAlignment = Enum.TextXAlignment.Center,
					Size = UDim2.new(1, 0, 0, textHeight),
				})
			end
		end

		local textHeight = self.props.bodyText and GetTextHeight(self.props.bodyText, font2, textSize, v, 200) or 0

		local middleContent = self.props.middleContent
		if self.props.bodyText then
			middleContent = function()
				return Roact.createElement(FitFrameOnAxis, {
					BackgroundTransparency = 1,
					contentPadding = UDim.new(0, 12),
					LayoutOrder = 2,
					minimumSize = UDim2.new(1, 0, 0, 0),
				}, {
					BodyText = Roact.createElement(GenericTextLabel, {
						BackgroundTransparency = 1,
						colorStyle = theme.TextDefault,
						fontStyle = font.Body,
						LayoutOrder = 1,
						Text = self.props.bodyText,
						RichText = self.props.richText,
						TextSize = textSize,
						TextXAlignment = Enum.TextXAlignment.Center,
						Size = UDim2.new(1, 0, 0, textHeight),
					}),
					CustomContent = self.props.middleContent and Roact.createElement(FitFrameOnAxis, {
						BackgroundTransparency = 1,
						LayoutOrder = 2,
						minimumSize = UDim2.new(1, 0, 0, 0),
					}, { Content = self.props.middleContent() }),
				})
			end
		end

		return Roact.createElement(Alert, {
			anchorPoint = self.props.anchorPoint,
			alertType = AlertType.Interactive,
			margin = {
				top = 0,
				bottom = self.props.bottomMargin,
				left = 24,
				right = 24,
			},
			maxWidth = maxWidth,
			minWidth = minWidth,
			buttonStackInfo = self.props.buttonStackInfo,
			middleContent = middleContent,
			isMiddleContentFocusable = self.props.isMiddleContentFocusable,
			onMounted = self.props.onMounted,
			onAbsoluteSizeChanged = self.props.onAbsoluteSizeChanged,
			position = self.props.position,
			screenSize = self.props.screenSize,
			title = self.props.title,
			titleContent = titleContent,
			footerContent = footerContent,
			isFooterContentFocusable = self.props.isFooterContentFocusable,
			onCloseClicked = self.props.onCloseClicked,
			defaultChildRef = self.props.defaultChildRef,
			isRoactGamepadEnabled = self.props.isRoactGamepadEnabled,
		})
	end)
end

return InteractiveAlert