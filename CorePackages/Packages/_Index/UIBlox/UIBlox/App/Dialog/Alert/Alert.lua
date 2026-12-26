local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local t = require(parent5.t)
local RoactGamepad = require(parent5.RoactGamepad)
local Cryo = require(parent5.Cryo)

local Images = require(parent3.ImageSet.Images)
local ImageSetComponent = require(parent4.Core.ImageSet.ImageSetComponent)
local withStyle = require(parent4.Core.Style.withStyle)

local ButtonStack = require(parent3.Button.ButtonStack)

local FitFrame = require(parent5.FitFrame)
local FitFrameOnAxis = FitFrame.FitFrameOnAxis

local AlertType = require(parent.Enum.AlertType)
local AlertTitle = require(parent.AlertTitle)

local Alert = Roact.PureComponent:extend("Alert")

Alert.validateProps = t.strictInterface({
	alertType = AlertType.isEnumValue,
	maxWidth = t.optional(t.number),
	minWidth = t.optional(t.number),
	margin = t.optional(t.table),

	anchorPoint = t.optional(t.Vector2),

	onMounted = t.optional(t.callback),

	onAbsoluteSizeChanged = t.optional(t.callback),

	position = t.optional(t.UDim2),

	screenSize = t.Vector2,

	title = t.string,

	titleContent = t.optional(t.callback),

	middleContent = t.optional(t.callback),

	buttonStackInfo = t.optional(ButtonStack.validateProps),

	footerContent = t.optional(t.callback),

	onCloseClicked = t.optional(t.callback),

	defaultChildRef = t.optional(t.union(t.table, t.callback)),

	isMiddleContentFocusable = t.optional(t.boolean),

	isFooterContentFocusable = t.optional(t.boolean),

	isRoactGamepadEnabled = t.optional(t.boolean),
})

Alert.defaultProps = {
	anchorPoint = Vector2.new(0.5, 0.5),
	margin = { top = 0, bottom = 24, left = 24, right = 24 },
	maxWidth = 400,
	minWidth = 272,
	position = UDim2.new(0.5, 0, 0.5, 0),
	isRoactGamepadEnabled = true,
}

function Alert:init()
	self.contentSize, self.changeContentSize = Roact.createBinding(Vector2.new(0, 0))

	self.middleContentRef = Roact.createRef()
	self.footerContentRef = Roact.createRef()
	self.buttonStackRef = Roact.createRef()
end

function Alert:didMount()
	if self.props.onMounted then
		self.props.onMounted()
	end
end

function Alert:render()
	local isMiddleContentFocusable = self.props.isMiddleContentFocusable
	local isFooterContentFocusable = self.props.isFooterContentFocusable
	local isRoactGamepadEnabled = self.props.isRoactGamepadEnabled

	local xOffset = math.clamp(
		self.props.screenSize.X - self.props.margin.left - self.props.margin.right,
		self.props.minWidth,
		self.props.maxWidth
	)

	return withStyle(function(p)
		local theme = p.Theme

		local transparency
		local color
		local transparency2

		if self.props.alertType == AlertType.Interactive then
			color = theme.BackgroundUIDefault.Color
			transparency2 = theme.BackgroundUIDefault.Transparency
			transparency = 1
		else
			transparency = theme.BackgroundUIContrast.Transparency
			transparency2 = 1
		end

		local buttonStackInfo = self.props.buttonStackInfo
		if buttonStackInfo then
			buttonStackInfo = Cryo.Dictionary.join(buttonStackInfo, {
				[Roact.Ref] = if isRoactGamepadEnabled then self.buttonStackRef else nil,
				NextSelectionUp = isRoactGamepadEnabled and isMiddleContentFocusable and self.middleContentRef or nil,

				NextSelectionDown = isRoactGamepadEnabled and isFooterContentFocusable and self.footerContentRef or nil,

				isRoactGamepadEnabled = isRoactGamepadEnabled,
			})
		end

		return Roact.createElement(
			if isRoactGamepadEnabled then RoactGamepad.Focusable[ImageSetComponent.Button] else ImageSetComponent.Button,
			{
				Position = self.props.position,
				AnchorPoint = self.props.anchorPoint,
				Size = self.contentSize:map(function(vector)
					return UDim2.new(0, vector.X, 0, vector.Y)
				end),
				BackgroundColor3 = theme.BackgroundUIDefault.Color,
				BackgroundTransparency = transparency,
				BorderSizePixel = 0,
				Image = Images["component_assets/circle_17"],
				ImageColor3 = color,
				ImageTransparency = transparency2,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(8, 8, 9, 9),
				AutoButtonColor = false,
				ClipsDescendants = true,
				Selectable = false,

				[Roact.Ref] = if isRoactGamepadEnabled then self.props.defaultChildRef else nil,
				[Roact.Change.AbsoluteSize] = self.props.onAbsoluteSizeChanged,
				defaultChild = if isRoactGamepadEnabled then self.buttonStackRef else nil,
			},
			{
				AlertContents = Roact.createElement(FitFrameOnAxis, {
					contentPadding = UDim.new(0, 24),
					margin = self.props.margin,
					minimumSize = UDim2.new(0, xOffset, 0, 0),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					[Roact.Change.AbsoluteSize] = function(guiObject)
						self.changeContentSize(guiObject.AbsoluteSize)
					end,
				}, {
					TitleContainer = Roact.createElement(AlertTitle, {
						layoutOrder = 1,
						margin = self.props.margin,
						maxWidth = self.props.maxWidth,
						minWidth = self.props.minWidth,
						screenSize = self.props.screenSize,
						title = self.props.title,
						titleContent = self.props.titleContent,
						onCloseClicked = self.props.onCloseClicked,
					}),
					MiddleContent = self.props.middleContent and Roact.createElement(
						if isRoactGamepadEnabled then RoactGamepad.Focusable[FitFrameOnAxis] else FitFrameOnAxis,
						{
							BackgroundTransparency = 1,
							LayoutOrder = 2,
							minimumSize = UDim2.new(1, 0, 0, 0),

							[Roact.Ref] = if isRoactGamepadEnabled then self.middleContentRef else nil,
							NextSelectionDown = isRoactGamepadEnabled
								and isMiddleContentFocusable
								and self.buttonStackRef
								or nil,
						},
						{ Content = self.props.middleContent() }
					),
					Footer = Roact.createElement(FitFrameOnAxis, {
						BackgroundTransparency = 1,
						contentPadding = UDim.new(0, 12),
						LayoutOrder = 3,
						minimumSize = UDim2.new(1, 0, 0, 0),
					}, {
						Buttons = buttonStackInfo and Roact.createElement(ButtonStack, buttonStackInfo),
						FooterContent = self.props.footerContent and Roact.createElement(
							if isRoactGamepadEnabled then RoactGamepad.Focusable[FitFrameOnAxis] else FitFrameOnAxis,
							{
								BackgroundTransparency = 1,
								LayoutOrder = 5,
								minimumSize = UDim2.new(1, 0, 0, 0),

								[Roact.Ref] = if isRoactGamepadEnabled then self.footerContentRef else nil,
								NextSelectionUp = isRoactGamepadEnabled
									and isFooterContentFocusable
									and self.buttonStackRef
									or nil,
							},
							{ Content = self.props.footerContent() }
						),
					}),
				}) or nil,
			}
		)
	end)
end

return Alert