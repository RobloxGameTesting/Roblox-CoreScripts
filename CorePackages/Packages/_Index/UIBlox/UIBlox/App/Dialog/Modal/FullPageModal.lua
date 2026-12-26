local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local UIBloxConfig = require(parent4.UIBloxConfig)

local Roact = require(parent5.Roact)
local t = require(parent5.t)

local FitFrame = require(parent5.FitFrame)
local FitFrameVertical = FitFrame.FitFrameVertical

local ButtonStack = require(parent3.Button.ButtonStack)

local ModalTitle = require(parent.ModalTitle)
local ModalWindow = require(parent.ModalWindow)

local FullPageModal = Roact.PureComponent:extend("FullPageModal")

FullPageModal.validateProps = t.strictInterface({
	screenSize = t.Vector2,
	[Roact.Children] = t.table,

	position = t.optional(t.UDim2),

	title = t.optional(t.string),

	marginSize = t.optional(t.number),

	buttonStackProps = t.optional(t.table),

	footerContent = t.optional(t.callback),

	onCloseClicked = t.optional(t.callback),

	distanceFromTop = t.optional(t.number),
})

FullPageModal.defaultProps = {
	marginSize = 24,
	distanceFromTop = 0,
}

function FullPageModal:init()
	self.state = {
		buttonFrameSize = Vector2.new(0, 0),
		footerContentSize = Vector2.new(0, 0),
		titleContainerSize = Vector2.new(0, ModalTitle:GetHeight()),
	}

	self.buttonFrameRef = if UIBloxConfig.didMountUpdateFullPageModal then Roact.createRef() else nil
	function self.changeButtonFrameSize(guiObject)
		if self.state.buttonFrameSize ~= guiObject.AbsoluteSize then
			self:setState({ buttonFrameSize = guiObject.AbsoluteSize })
		end
	end

	self.footerContentRef = if UIBloxConfig.didMountUpdateFullPageModal then Roact.createRef() else nil
	function self.changeFooterContentSize(guiObject)
		if self.state.footerContentSize ~= guiObject.AbsoluteSize then
			self:setState({ footerContentSize = guiObject.AbsoluteSize })
		end
	end

	function self.changeTitleContainerSize(guiObject)
		if self.state.titleContainerSize ~= guiObject.AbsoluteSize then
			self:setState({ titleContainerSize = guiObject.AbsoluteSize })
		end
	end
end

if UIBloxConfig.didMountUpdateFullPageModal then
	function FullPageModal:didMount()
		if self.buttonFrameRef.current then
			self:setState({ buttonFrameSize = self.buttonFrameRef.current.AbsoluteSize })
		end
		if self.footerContentRef.current then
			self:setState({ footerContentSize = self.footerContentRef.current.AbsoluteSize })
		end
	end
end

function FullPageModal:render()
	return Roact.createElement(ModalWindow, {
		isFullHeight = true,
		screenSize = self.props.screenSize,
		position = self.props.position,
		distanceFromTop = self.props.distanceFromTop,
	}, {
		TitleContainer = Roact.createElement(ModalTitle, {
			title = self.props.title,
			onCloseClicked = self.props.onCloseClicked,
			onTitleSizeChanged = self.changeTitleContainerSize,
		}),
		Content = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, -self.state.titleContainerSize.Y),
			Position = UDim2.new(0, 0, 0, self.state.titleContainerSize.Y),
			BackgroundTransparency = 1,
		}, {
			Roact.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
			}),
			Roact.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 0),
				PaddingRight = UDim.new(0, 0),
				PaddingBottom = UDim.new(0, 24),
			}),
			MiddleContent = Roact.createElement("Frame", {
				Size = UDim2.new(
					1,
					-2 * self.props.marginSize,
					1,
					-(self.state.buttonFrameSize.Y + self.state.footerContentSize.Y)
				),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				ZIndex = 2,
			}, self.props[Roact.Children]),
			Buttons = self.props.buttonStackProps and Roact.createElement(FitFrameVertical, {
				BackgroundTransparency = 1,
				width = UDim.new(1, 0),
				LayoutOrder = 2,
				[Roact.Change.AbsoluteSize] = self.changeButtonFrameSize,
				[Roact.Ref] = if UIBloxConfig.didMountUpdateFullPageModal then self.buttonFrameRef else nil,
			}, {
				Padding = Roact.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 24),
					PaddingRight = UDim.new(0, 24),
				}),
				Roact.createElement(ButtonStack, self.props.buttonStackProps),
			}),
			BottomFrame = if self.props.footerContent
				then Roact.createElement("Frame", {
					Size = UDim2.new(1, -2 * self.props.marginSize, 0, 0),
					LayoutOrder = 3,
					BackgroundTransparency = 1,
					AutomaticSize = Enum.AutomaticSize.Y,
					[Roact.Change.AbsoluteSize] = self.changeFooterContentSize,
					[Roact.Ref] = if UIBloxConfig.didMountUpdateFullPageModal then self.footerContentRef else nil,
				}, {
					ContentPadding = Roact.createElement("UIPadding", {
						PaddingTop = UDim.new(0, 24),
					}),
					ListLayout = Roact.createElement("UIListLayout", {
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					FooterContent = self.props.footerContent(),
				})
				else nil,
		}),
	})
end

return FullPageModal