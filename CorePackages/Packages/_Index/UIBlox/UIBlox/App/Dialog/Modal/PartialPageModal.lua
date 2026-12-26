local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local t = require(parent5.t)

local ButtonStack = require(parent3.Button.ButtonStack)
local CloseButtonIcon = require(script.Parent.Enum.CloseButtonIcon)

local FitFrame = require(parent5.FitFrame)
local FitFrameVertical = FitFrame.FitFrameVertical

local ModalTitle = require(parent.ModalTitle)
local ModalWindow = require(parent.ModalWindow)

local PartialPageModal = Roact.PureComponent:extend("PartialPageModal")

PartialPageModal.validateProps = t.strictInterface({
	screenSize = t.Vector2,
	[Roact.Children] = t.table,

	position = t.optional(t.UDim2),
	anchorPoint = t.optional(t.Vector2),

	title = t.optional(t.string),

	titleBackgroundImageProps = t.optional(t.strictInterface({
		image = t.string,

		imageHeight = t.number,
		text = t.optional(t.string),
	})),

	bottomPadding = t.optional(t.number),

	marginSize = t.optional(t.number),

	buttonStackProps = t.optional(ButtonStack.validateProps),

	footerContent = t.optional(t.callback),

	closeButtonIcon = t.optional(CloseButtonIcon.isEnumValue),

	onCloseClicked = t.optional(t.callback),

	contentPadding = t.optional(t.UDim),
})

PartialPageModal.defaultProps = {
	marginSize = 24,
	closeButtonIcon = CloseButtonIcon.Close,
}

function PartialPageModal:render()
	local screenSize = self.props.screenSize
	local bottomPadding = self.props.bottomPadding or 24

	if not ModalWindow:isFullWidth(screenSize.X) then
		bottomPadding = 24
	end

	return Roact.createElement(ModalWindow, {
		isFullHeight = false,
		screenSize = screenSize,
		position = self.props.position,
		anchorPoint = self.props.anchorPoint,
	}, {
		TitleContainer = Roact.createElement(ModalTitle, {
			title = self.props.title,
			titleBackgroundImageProps = self.props.titleBackgroundImageProps,
			closeButtonIcon = self.props.closeButtonIcon,
			onCloseClicked = self.props.onCloseClicked,
		}),
		Content = Roact.createElement(FitFrameVertical, {
			Position = UDim2.new(0, 0, 0, ModalTitle.TITLE_HEIGHT),
			width = UDim.new(1, 0),
			margin = {
				top = 0,
				bottom = bottomPadding,
				left = 0,
				right = 0,
			},
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			BackgroundTransparency = 1,
			contentPadding = self.props.contentPadding,
			LayoutOrder = 1,
		}, {
			MiddlContent = Roact.createElement(FitFrameVertical, {
				width = UDim.new(1, -2 * self.props.marginSize),
				BackgroundTransparency = 1,
			}, self.props[Roact.Children]),
			Buttons = self.props.buttonStackProps and Roact.createElement(FitFrameVertical, {
				BackgroundTransparency = 1,
				width = UDim.new(1, 0),
				LayoutOrder = 2,
			}, {
				Padding = Roact.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 24),
					PaddingRight = UDim.new(0, 24),
				}),
				Roact.createElement(ButtonStack, self.props.buttonStackProps),
			}),
			BottomFrame = if self.props.footerContent
				then Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 0),
					LayoutOrder = 3,
					BackgroundTransparency = 1,
					AutomaticSize = Enum.AutomaticSize.Y,
				}, { FooterContent = self.props.footerContent() })
				else nil,
		}),
	})
end

return PartialPageModal