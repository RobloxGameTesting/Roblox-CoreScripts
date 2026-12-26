local Package = script.Parent.Parent.Parent.Parent
local Roact = require(Package.Roact)
local t = require(Package.t)
local Cryo = require(Package.Cryo)
local RoactGamepad = require(Package.RoactGamepad)
local Foundation = require(Package.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local withStyle = require(Package.UIBlox.Core.Style.withStyle)
local ImageSetComponent = require(Package.UIBlox.Core.ImageSet.ImageSetComponent)
local Controllable = require(Package.UIBlox.Core.Control.Controllable)
local ControlState = require(Package.UIBlox.Core.Control.Enum.ControlState)

local FitTextLabel = require(Package.FitFrame).FitTextLabel
local FitFrameHorizontal = require(Package.FitFrame).FitFrameHorizontal

local InputButton = Roact.PureComponent:extend("InputButton")

InputButton.validateProps = t.strictInterface({
	text = t.string,
	size = t.optional(t.UDim2),
	image = t.table,
	imageColor = t.Color3,
	fillImage = t.optional(t.table),
	fillImageSize = t.optional(t.UDim2),
	fillImageColor = t.optional(t.Color3),
	selectedColor = t.Color3,
	textColor = t.Color3,
	transparency = t.number,
	onActivated = t.callback,
	isDisabled = t.optional(t.boolean),
	layoutOrder = t.optional(t.number),
	frameRef = t.optional(t.table),

	NextSelectionLeft = t.optional(t.table),
	NextSelectionRight = t.optional(t.table),
	NextSelectionUp = t.optional(t.table),
	NextSelectionDown = t.optional(t.table),
	SelectionImageObject = t.optional(t.table),

	isRoactGamepadEnabled = t.optional(t.boolean),
})

InputButton.defaultProps = {
	layoutOrder = 0,
	isDisabled = false,
	isRoactGamepadEnabled = true,
}

function InputButton:init()
	self.state = {
		outerImage = self.props.image,
		outerTransparency = 1,
		outerImageColor = self.props.imageColor,
		innerImage = self.props.image,
		innerImageColor = self.props.fillImageColor,
		innerTransparency = 1,
	}

	function self.changeSprite(p)
		if p == ControlState.Hover then
			if not self.props.isDisabled then
				self:setState({ outerImageColor = self.props.selectedColor })
			end
		elseif p == ControlState.Default then
			self:setState({ outerImageColor = self.props.imageColor })
		end
	end

	if not self.props.size then
		self.sizeBinding, self.updateSizeBinding = Roact.createBinding(UDim2.new(1, 0, 0, 26))

		function self.textAbsoluteSizeChanged(guiObject)
			local y = 26
			if y < guiObject.AbsoluteSize.Y then
				y = guiObject.AbsoluteSize.Y
			end
			self.updateSizeBinding(UDim2.new(1, 0, 0, y))
		end
	end
end

function InputButton:render()
	return withStyle(function(p)
		local font = p.Font
		local textSize = font.Body.RelativeSize * font.BaseSize
		local bodyFont = font.Body.Font

		local props = {
			LayoutOrder = 2,
			BackgroundTransparency = 1,

			Text = self.props.text,
			TextXAlignment = Enum.TextXAlignment.Left,

			TextSize = textSize,
			FontFace = normalizeFontFace(bodyFont),
			TextWrapped = true,
			TextColor3 = self.props.textColor,
			TextTransparency = self.props.transparency,
		}
		local component
		local v = "Frame"
		local flag = false
		if self.props.size then
			component = "TextButton"

			props = Cryo.Dictionary.join(props, {
				Size = UDim2.new(1, -34, 0, 26),
				AutomaticSize = Enum.AutomaticSize.Y,
				[Roact.Event.Activated] = not self.props.isDisabled and self.props.onActivated or nil,
			})
		else
			flag = true
			v = FitFrameHorizontal
			component = FitTextLabel
			props = Cryo.Dictionary.join(props, {
				Font = normalizeFontFace(bodyFont),
				FontFace = Cryo.None,
				width = FitTextLabel.Width.FitToText,
				onActivated = self.props.onActivated,
				[Roact.Change.AbsoluteSize] = self.textAbsoluteSizeChanged,
			})
		end

		local fillImage = self.props.fillImage

		return Roact.createElement(
			if self.props.isRoactGamepadEnabled then RoactGamepad.Focusable[v] else v,
			{
				Size = not flag and (self.props.size or self.sizeBinding) or nil,
				height = flag and UDim.new(0, 26) or nil,
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				LayoutOrder = self.props.layoutOrder,
				[Roact.Ref] = self.props.frameRef,
				SelectionImageObject = self.props.SelectionImageObject,
				FillDirection = flag and Enum.FillDirection.Horizontal or nil,
				VerticalAlignment = flag and Enum.VerticalAlignment.Center or nil,
				contentPadding = flag and UDim.new(0, 8) or nil,
				NextSelectionLeft = self.props.NextSelectionLeft,
				NextSelectionRight = self.props.NextSelectionRight,
				NextSelectionUp = self.props.NextSelectionUp,
				NextSelectionDown = self.props.NextSelectionDown,
				inputBindings = if self.props.isRoactGamepadEnabled
					then {
						Activated = RoactGamepad.Input.onBegin(Enum.KeyCode.ButtonA, self.props.onActivated),
					}
					else nil,
			},
			{
				HorizontalLayout = not flag and Roact.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, 8),
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}) or nil,
				Padding = not flag and Roact.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 8),
				}) or nil,
				InputButtonImage = Roact.createElement(Controllable, {
					controlComponent = {
						component = ImageSetComponent.Button,
						props = {
							BackgroundTransparency = 1,
							Size = UDim2.new(0, 26, 0, 26),
							Image = self.props.image,
							ImageTransparency = self.props.transparency,
							ScaleType = self.props.buttonSliceType,
							SliceCenter = self.props.buttonSliceCenter,
							ImageColor3 = self.state.outerImageColor,
							[Roact.Event.Activated] = self.props.onActivated,
							LayoutOrder = 1,
						},
						children = {
							InputFillImage = fillImage and Roact.createElement(ImageSetComponent.Label, {
								BackgroundTransparency = 1,
								Size = self.props.fillImageSize,
								Image = fillImage,
								ImageTransparency = self.props.transparency,
								ImageColor3 = self.props.fillImageColor,
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = UDim2.new(0.5, 0, 0.5, 0),
							}),
						},
					},
					isDisabled = self.props.isDisabled,

					onStateChanged = function(_, p)
						self.changeSprite(p)
					end,
				}),

				InputButtonText = self.props.text ~= "" and Roact.createElement(Controllable, {
					controlComponent = {
						component = component,
						props = props,
					},
					isDisabled = self.props.isDisabled,
					onStateChanged = function(_, p)
						self.changeSprite(p)
					end,
				}),
			}
		)
	end)
end

return Roact.forwardRef(function(p, frameRef)
	return Roact.createElement(
		InputButton,
		Cryo.Dictionary.join(p, { frameRef = frameRef })
	)
end)