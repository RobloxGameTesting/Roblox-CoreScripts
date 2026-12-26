local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local Roact = require(parent5.Roact)
local t = require(parent5.t)

local GetTextSize = require(parent4.Core.Text.GetTextSize)
local Images = require(parent4.App.ImageSet.Images)
local memoize = require(parent4.Utility.memoize)
local withStyle = require(parent4.Core.Style.withStyle)
local validateColorInfo = require(parent4.Core.Style.Validator.validateColorInfo)
local ButtonType = require(parent3.Button.Enum.ButtonType)
local FoundationButtonUtils = require(parent3.Button.FoundationButtonUtils)
local StandardButtonSize = require(parent4.Core.Button.Enum.StandardButtonSize)
local UIBloxConfig = require(parent4.UIBloxConfig)

local vector2 = Vector2.new(36, 36)

local Small = StandardButtonSize.Small

local function getTextHeight(p, font, p2, x) -- 2 equivalent calls inferred from this helper
	local vector2 = Vector2.new(x, 10000)
	local textSize = GetTextSize(p, p2, font, vector2)
	return textSize.Y
end

local ToastContainer = Roact.PureComponent:extend("ToastContainer")

ToastContainer.validateProps = t.strictInterface({
	anchorPoint = t.optional(t.Vector2),
	buttonText = t.optional(t.string),
	fitHeight = t.optional(t.boolean),
	iconColorStyle = t.optional(validateColorInfo),

	iconImage = t.optional(t.union(t.table, t.string, t.callback)),
	iconSize = t.optional(t.Vector2),
	iconChildren = t.optional(t.table),
	layoutOrder = t.optional(t.integer),
	onActivated = t.optional(t.callback),
	onTouchSwipe = t.optional(t.callback),
	padding = t.numberMin(0),
	position = t.UDim2,
	pressedScale = t.optional(t.number),
	renderToast = t.callback,
	size = t.UDim2,
	sizeConstraint = t.optional(t.table),
	toastSubtitle = t.optional(t.string),
	toastTitle = t.string,
	buttonType = t.optional(ButtonType.isEnumValue),
})

ToastContainer.defaultProps = {
	anchorPoint = Vector2.new(0, 0),
	fitHeight = true,
	padding = 12,
	position = UDim2.new(0, 0, 0, 0),
	size = UDim2.new(1, -24, 0, 0),
	sizeConstraint = {
		MaxSize = Vector2.new(400, math.huge),
		MinSize = Vector2.new(24, 60),
	},
}

function ToastContainer:init()
	self.containerRef = Roact.createRef()
	self.isMounted = false

	self.state = {
		containerWidth = 0,
		pressed = false,
		subtitleHeight = 0,
		titleHeight = 0,
	}

	function self.getIconSize()
		local iconSize = self.props.iconSize
		local iconImage = self.props.iconImage
		local imagesResolutionScale = Images.ImagesResolutionScale
		if iconImage then
			if iconSize then
				return iconSize
			elseif iconImage.ImageRectSize and imagesResolutionScale and imagesResolutionScale > 0 then
				return iconImage.ImageRectSize / imagesResolutionScale
			end
			return vector2
		end

		return Vector2.new(0, 0)
	end

	function self.onButtonInputBegan(_, input)
		if
			input.UserInputState == Enum.UserInputState.Begin
			and (
				input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseButton1
			)
			and not self.state.pressed
		then
			self:setState({ pressed = true })
		end
	end

	function self.onButtonInputEnded()
		if self.state.pressed then
			self:setState({ pressed = false })
		end
	end

	function self.getTextHeights(p)
		local iconImage = self.props.iconImage
		local iconSize = self.getIconSize()
		local buttonText = self.props.buttonText
		local onActivated = self.props.onActivated
		local padding = self.props.padding
		local toastSubtitle = self.props.toastSubtitle
		local toastTitle = self.props.toastTitle

		local font = p.Font
		local header2 = font.Header2
		local captionBody = font.CaptionBody

		local v = self.state.containerWidth - padding * 2
		if iconImage then
			v = v - iconSize.X - padding
		end

		if buttonText and onActivated and not self.showCompactToast() then
			v = v - self.getButtonDimensions(p).X - self.getButtonGap()
		end

		local header2Font = header2.Font
		local product = header2.RelativeSize * font.BaseSize
		local textHeight = math.max(0, getTextHeight(toastTitle, header2Font, product, v)) -- inferred equivalent call

		local textHeight2 = 0
		if toastSubtitle then
			local captionBodyFont = captionBody.Font
			local product2 = captionBody.RelativeSize * font.BaseSize
			textHeight2 = math.max(0, getTextHeight(toastSubtitle, captionBodyFont, product2, v)) -- inferred equivalent call
		end

		return textHeight2, textHeight
	end

	function self.showCompactToast(): boolean
		return self.state.containerWidth < 400
	end

	function self.getButtonGap()
		return if UIBloxConfig.useFoundationToastButtonSizing then self.props.padding else 0
	end

	function self.showPressed()
		if not self.props.buttonText and self.props.onActivated then
			return self.state.pressed
		end

		return nil
	end

	self.getButtonDimensions = memoize(function(p)
		local buttonText = self.props.buttonText
		local onActivated = self.props.onActivated
		if not buttonText or not onActivated then
			return Vector2.new(0, 0)
		end

		local fitContentSize
		if UIBloxConfig.useFoundationToastButtonSizing and UIBloxConfig.useFoundationButton then
			fitContentSize = FoundationButtonUtils.getFitContentSize(buttonText, Small, p.Tokens)
		end

		if not fitContentSize then
			local font = p.Font.Header2.Font
			local product = p.Font.Header2.RelativeSize * p.Font.BaseSize
			local vector2
			if UIBloxConfig.useFoundationToastButtonSizing then
				vector2 = Vector2.new(32, 16)
			else
				vector2 = Vector2.new(40, 40)
			end

			fitContentSize = vector2 + GetTextSize(buttonText, product, font, Vector2.new(1000, 1000))
		end

		if not self.showCompactToast() then
			return fitContentSize
		end
		return Vector2.new(math.min(fitContentSize.X, 200), fitContentSize.Y)
	end)
end

function ToastContainer:render()
	local iconImage = self.props.iconImage
	local iconSize = self.getIconSize()
	local padding = self.props.padding
	local toastSubtitle = self.props.toastSubtitle
	local toastTitle = self.props.toastTitle
	return withStyle(function(p)
		local textHeights, yOffset = self.getTextHeights(p)
		local yOffset2 = yOffset + textHeights
		local buttonDimensions = self.getButtonDimensions(p)
		local y = buttonDimensions.Y

		local size = self.props.size
		if self.props.fitHeight then
			local yOffset3 = math.max(iconSize.Y, yOffset2)
				+ padding * 2
				+ (if self.showCompactToast() and self.props.buttonText and self.props.onActivated then y + self.getButtonGap() else 0)

			size = UDim2.new(size.X.Scale, size.X.Offset, 0, yOffset3)
		end

		local theme = p.Theme
		local font = p.Font
		local header2 = font.Header2
		local captionBody = font.CaptionBody

		return Roact.createElement("TextButton", {
			AnchorPoint = self.props.anchorPoint,
			BackgroundTransparency = 1,
			LayoutOrder = self.props.layoutOrder,
			Position = self.props.position,
			Size = size,
			Text = "",
			[Roact.Change.AbsoluteSize] = function(guiObject)
				if self.state.containerWidth ~= guiObject.AbsoluteSize.X then
					self:setState({ containerWidth = guiObject.AbsoluteSize.X })
				end
			end,
			[Roact.Event.Activated] = if not self.props.buttonText then self.props.onActivated else nil,
			[Roact.Event.InputBegan] = self.onButtonInputBegan,
			[Roact.Event.InputEnded] = self.onButtonInputEnded,
			[Roact.Event.TouchSwipe] = self.props.onTouchSwipe,
			[Roact.Ref] = self.containerRef,
		}, {
			UISizeConstraint = Roact.createElement("UISizeConstraint", self.props.sizeConstraint),
			Toast = self.props.renderToast({
				buttonProps = if self.props.buttonText and self.props.onActivated
					then {
						buttonDimensions = self.getButtonDimensions(p),
						buttonText = self.props.buttonText,
						onActivated = self.props.onActivated,
						buttonType = self.props.buttonType,
					}
					else nil,

				iconProps = iconImage and {
					colorStyle = self.props.iconColorStyle,
					Image = iconImage,
					Size = UDim2.new(0, iconSize.X, 0, iconSize.Y),
				} or nil,
				iconChildren = self.props.iconChildren,

				isCompact = if self.props.buttonText and self.props.onActivated then self.showCompactToast() else nil,
				padding = padding,
				pressed = self.showPressed(),
				pressedScale = self.props.pressedScale,
				subtitleTextProps = toastSubtitle and {
					colorStyle = theme.TextEmphasis,
					fontStyle = captionBody,
					Size = UDim2.new(1, 0, 0, textHeights),
					Text = toastSubtitle,
				} or nil,
				textFrameSize = UDim2.new(1, iconImage and -iconSize.X - padding or 0, 0, yOffset2),
				titleTextProps = {
					colorStyle = theme.TextEmphasis,
					fontStyle = header2,
					Size = UDim2.new(1, 0, 0, yOffset),
					Text = toastTitle,
				},
			}),
		})
	end)
end

function ToastContainer:didMount()
	self:setState({
		containerWidth = self.containerRef.current and self.containerRef.current.AbsoluteSize.X or 0,
	})
end

return ToastContainer