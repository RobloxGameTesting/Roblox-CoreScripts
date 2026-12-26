local Package = script.Parent.Parent.Parent

local Roact = require(Package.Roact)
local t = require(Package.t)
local Foundation = require(Package.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local Images = require(Package.UIBlox.App.ImageSet.Images)
local ImageSetComponent = require(Package.UIBlox.Core.ImageSet.ImageSetComponent)
local withStyle = require(Package.UIBlox.Core.Style.withStyle)
local RoundedFrame = require(Package.UIBlox.App.Menu.RoundedFrame)

local ModalBottomSheetButton = Roact.PureComponent:extend("ModalBottomSheetButton")
local imageRectSize = Images["component_assets/circle_17"].ImageRectSize
local imageRectOffset = Images["component_assets/circle_17"].ImageRectOffset

local v = 8 * Images.ImagesResolutionScale
local v2 = 8 * Images.ImagesResolutionScale
local rect = Rect.new(v, v2, imageRectSize.x - v, imageRectSize.y - v2)
local offset = 8 * Images.ImagesResolutionScale

ModalBottomSheetButton.validateProps = t.strictInterface({
	icon = t.optional(t.union(t.table, t.string)),
	text = t.optional(t.string),
	onActivated = t.optional(t.callback),
	renderRightElement = t.optional(t.callback),

	showImage = t.boolean,
	isFixed = t.boolean,
	onActivatedAndDismissed = t.callback,
	elementHeight = t.integer,
	hasRoundBottom = t.boolean,
	hasRoundTop = t.boolean,
	LayoutOrder = t.integer,
	stayOnActivated = t.optional(t.boolean),
})

ModalBottomSheetButton.defaultProps = {
	icon = {},
	text = "",
	onActivated = function() end,
}

function ModalBottomSheetButton:init()
	self.pressed, self.updatePressed = Roact.createBinding(false)
	self.ref = Roact.createRef()
	function self.onColorChange(imageColor)
		if not self.ref.current then
			return
		end
		self.ref.current.ImageColor3 = imageColor
	end

	function self.onInputBegan(input): boolean
		return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
	end
	function self.onInputEnd(input): boolean
		return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
	end
end

function ModalBottomSheetButton:render()
	local hasRoundTop = self.props.hasRoundTop
	local hasRoundBottom = self.props.hasRoundBottom
	local imageRectSize2, imageRectOffset2
	local rect2

	local x = imageRectSize.X
	local halfX = x / 2

	if hasRoundTop and hasRoundBottom then
		imageRectSize2 = imageRectSize
		imageRectOffset2 = imageRectOffset
		rect2 = rect
	elseif hasRoundTop then
		imageRectSize2 = Vector2.new(x, halfX)
		imageRectOffset2 = imageRectOffset
		rect2 = Rect.new(halfX - 1, halfX - 1, halfX + 1, halfX)
	elseif hasRoundBottom then
		imageRectSize2 = Vector2.new(x, halfX)
		imageRectOffset2 = imageRectOffset + Vector2.new(0, halfX)
		rect2 = Rect.new(halfX - 1, 0, halfX + 1, 1)
	else
		imageRectSize2 = Vector2.new(1, 1)
		imageRectOffset2 = imageRectOffset + Vector2.new(halfX, halfX)
	end

	local elementHeight = self.props.elementHeight

	local udim = if self.props.isFixed then UDim2.new(0, 300, 0, elementHeight) else UDim2.new(1, -32, 0, elementHeight)

	local offset2 = 24
	if self.props.showImage or self.props.renderRightElement then
		offset2 = 12
	end

	local currentOffset = offset2
	local scaledElementHeight = elementHeight * 0.8
	if self.props.showImage then
		currentOffset = currentOffset + scaledElementHeight + offset2
	end
	if self.props.renderRightElement then
		currentOffset = currentOffset + scaledElementHeight + offset2
	end

	return withStyle(function(p)
		local theme = p.Theme
		local font = p.Font

		local imageColor = self.pressed:map(function(value)
			return if value then theme.BackgroundOnPress.Color else theme.BackgroundUIDefault.Color
		end)
		local imageTransparency = self.pressed:map(function(value)
			return if value then theme.BackgroundOnPress.Transparency else theme.BackgroundUIDefault.Transparency
		end)
		local color = theme.TextEmphasis.Color
		local transparency = theme.TextEmphasis.Transparency

		local button = Roact.createElement("ImageButton", {
			AutoButtonColor = false,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = rect2,
			Image = Images["component_assets/circle_17"].Image,
			ImageColor3 = imageColor,
			ImageRectSize = imageRectSize2,
			ImageRectOffset = imageRectOffset2,
			ImageTransparency = imageTransparency,
			Size = UDim2.fromScale(1, 1),
			LayoutOrder = self.props.LayoutOrder,
			[Roact.Ref] = self.ref,
			[Roact.Event.Activated] = self.props.onActivatedAndDismissed,
			[Roact.Event.InputBegan] = function(_, p)
				if self.onInputBegan(p) then
					self.updatePressed(true)
				end
			end,
			[Roact.Event.InputEnded] = function(_, p)
				if self.onInputEnd(p) then
					self.updatePressed(false)
				end
			end,
		}, {
			buttonContents = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
			}, {
				horizontalLayout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, offset2),
				}),
				padding = Roact.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, offset2),
					PaddingTop = UDim.new(0.1, 0),
					PaddingBottom = UDim.new(0.1, 0),
				}),
				icon = self.props.showImage and Roact.createElement(ImageSetComponent.Label, {
					Image = self.props.icon,
					ImageColor3 = color,
					ImageTransparency = transparency,
					BackgroundTransparency = 1,
					Size = UDim2.new(0, scaledElementHeight, 0, scaledElementHeight),
					LayoutOrder = 1,
				}) or nil,
				textLabel = Roact.createElement("TextLabel", {
					TextXAlignment = Enum.TextXAlignment.Left,
					BackgroundTransparency = 1,
					Size = UDim2.new(1, -currentOffset, 1, 0),
					Text = self.props.text,
					TextTransparency = transparency,
					FontFace = normalizeFontFace(font.Header2.Font),
					TextColor3 = color,
					TextSize = font.Header2.RelativeSize * font.BaseSize,
					TextTruncate = Enum.TextTruncate.AtEnd,
					LayoutOrder = 2,
				}),
				rightContainer = self.props.renderRightElement and Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.new(0, scaledElementHeight, 0, scaledElementHeight),
					LayoutOrder = 3,
				}, {
					hint = self.props.renderRightElement(),
				}),
			}),
			bottomBorder = not hasRoundBottom and Roact.createElement("Frame", {
				LayoutOrder = 0,
				BackgroundTransparency = 1,
				BackgroundColor3 = theme.Divider.Color,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 1),
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 0, 1, 0),
			}),
		})

		return Roact.createElement("Frame", {
			LayoutOrder = self.props.LayoutOrder,
			Size = udim,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, {
			Background = Roact.createElement(RoundedFrame, {
				zIndex = -1,
				background = theme.BackgroundUIDefault,
				topCornerRadius = if hasRoundTop then UDim.new(0, offset) else nil,
				bottomCornerRadius = if hasRoundBottom then UDim.new(0, offset) else nil,
			}),
			Button = button,
		})
	end)
end

return ModalBottomSheetButton