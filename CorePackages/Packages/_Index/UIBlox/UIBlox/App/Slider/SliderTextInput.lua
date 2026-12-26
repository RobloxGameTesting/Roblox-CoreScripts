local UserInputService = game:GetService("UserInputService")

local Package = script.Parent.Parent.Parent.Parent

local Roact = require(Package.Roact)
local t = require(Package.t)
local Foundation = require(Package.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local ReactUtils = require(Package.ReactUtils)
local EventConnection = ReactUtils.EventConnection

local ImageSetComponent = require(Package.UIBlox.Core.ImageSet.ImageSetComponent)
local Images = require(Package.UIBlox.App.ImageSet.Images)
local withStyle = require(Package.UIBlox.Core.Style.withStyle)

local divideTransparency = require(Package.UIBlox.Utility.divideTransparency)

local SliderTextInput = Roact.PureComponent:extend("SliderTextInput")
SliderTextInput.validateProps = t.strictInterface({
	position = t.optional(t.union(t.UDim2, t.table)),
	anchorPoint = t.optional(t.Vector2),
	value = t.number,
	min = t.number,
	max = t.number,
	disabled = t.optional(t.boolean),
	stepInterval = t.numberPositive,
	onValueChanged = t.callback,
	layoutOrder = t.optional(t.integer),
})

SliderTextInput.defaultProps = { disabled = false }

function SliderTextInput:init()
	self.textBoxRef = Roact.createRef()
end

function SliderTextInput:render()
	return withStyle(function(p)
		local v = if self.props.disabled then 2 else 1
		local textTransparency = divideTransparency(p.Theme.TextDefault.Transparency, v)

		local imageTransparency = divideTransparency(p.Theme.Divider.Transparency, v)

		local imageTransparency2 = divideTransparency(p.Theme.BackgroundUIContrast.Transparency, v)

		return Roact.createElement(ImageSetComponent.Label, {
			BackgroundTransparency = 1,
			Image = Images["component_assets/circle_16"],
			ImageColor3 = p.Theme.BackgroundUIContrast.Color,
			ImageTransparency = imageTransparency2,
			Position = self.props.position,
			AnchorPoint = self.props.anchorPoint,
			ScaleType = Enum.ScaleType.Slice,
			Size = UDim2.fromOffset(56, 36),
			SliceCenter = Rect.new(8, 8, 8, 8),
			LayoutOrder = self.props.layoutOrder,
		}, {
			Border = Roact.createElement(ImageSetComponent.Label, {
				BackgroundTransparency = 1,
				Image = Images["component_assets/circle_17_stroke_1"],
				ImageColor3 = p.Theme.Divider.Color,
				ImageTransparency = imageTransparency,
				ScaleType = Enum.ScaleType.Slice,
				Size = UDim2.fromScale(1, 1),
				SliceCenter = Rect.new(8, 8, 8, 8),
			}),
			TextBox = Roact.createElement("TextBox", {
				[Roact.Ref] = self.textBoxRef,
				BackgroundTransparency = 1,
				ClearTextOnFocus = false,
				FontFace = normalizeFontFace(p.Font.Body.Font),
				TextSize = p.Font.Body.RelativeSize * p.Font.BaseSize,
				TextColor3 = p.Theme.TextDefault.Color,
				TextTransparency = textTransparency,
				Size = UDim2.fromScale(1, 1),
				Text = tostring(self.props.value),
				TextScaled = true,
				TextEditable = not self.props.disabled,
				ZIndex = 2,

				[Roact.Event.Focused] = self.props.disabled and function(textBox)
					textBox:ReleaseFocus()
				end or nil,
				[Roact.Event.FocusLost] = function(guiObject, _)
					local v = tonumber(guiObject.Text)

					if v == nil then
						guiObject.Text = tostring(self.props.value)
						return
					end

					v = math.clamp(
						math.floor(v / self.props.stepInterval + 0.5) * self.props.stepInterval,
						self.props.min,
						self.props.max
					)

					self.props.onValueChanged(v)
				end,
			}, {
				TextSizeConstraint = Roact.createElement("UITextSizeConstraint", {
					MinTextSize = p.Font.Body.RelativeMinSize * p.Font.BaseSize,
					MaxTextSize = p.Font.Body.RelativeSize * p.Font.BaseSize,
				}),
			}),
			UserInputConnection = not self.props.disabled and Roact.createElement(EventConnection, {
				event = UserInputService.InputBegan,
				callback = function(input, _)
					if input.UserInputType ~= Enum.UserInputType.Keyboard then
						return
					end

					if UserInputService:GetFocusedTextBox() ~= self.textBoxRef.current then
						return
					end

					local v = 0
					if input.KeyCode == Enum.KeyCode.Up then
						v = 1
					elseif input.KeyCode == Enum.KeyCode.Down then
						v = -1
					end

					if
						UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
						or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
					then
						v *= 10
					end

					if v ~= 0 then
						local sum = self.props.value + self.props.stepInterval * v
						local clamped = math.clamp(
							math.floor(sum / self.props.stepInterval + 0.5) * self.props.stepInterval,
							self.props.min,
							self.props.max
						)

						if clamped ~= self.props.value then
							self.props.onValueChanged(clamped)
						end
					end
				end,
			}),
		})
	end)
end

function SliderTextInput:didMount()
	pcall(function()
		self.textBoxRef.current.TextInputType = Enum.TextInputType.Number
	end)
end

return SliderTextInput