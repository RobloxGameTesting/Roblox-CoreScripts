local CorePackages = game:GetService("CorePackages")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local UIBlox = InGameMenuDependencies.UIBlox
local Cryo = InGameMenuDependencies.Cryo
local t = InGameMenuDependencies.t

local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle
local Foundation = require(CorePackages.Packages.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local FFlagCoreUiMigrateUIBloxToFoundation = require(CorePackages.Workspace.Packages.SharedFlags).FFlagCoreUiMigrateUIBloxToFoundation

local fn = if FFlagCoreUiMigrateUIBloxToFoundation
	then Foundation.UNSTABLE.withCursorMigration
	else UIBlox.App.SelectionImage.withSelectionCursorProvider

local v =
	if FFlagCoreUiMigrateUIBloxToFoundation then Foundation.Enums.CursorType else UIBlox.App.SelectionImage.CursorKind

local parent = script.Parent.Parent

local ExternalEventConnection = require(parent.Utility.ExternalEventConnection)
local FocusHandler = require(script.Parent.Connection.FocusHandler)
local Slider = require(script.Parent.Slider)
local AssetImage = require(script.Parent.AssetImage)

local SliderWithInput = Roact.PureComponent:extend("SliderWithInput")
SliderWithInput.defaultProps = { width = UDim.new(1, 0) }

SliderWithInput.validateProps = t.intersection(
	t.strictInterface({
		min = t.number,

		max = t.number,

		stepInterval = t.numberPositive,

		keyboardInputStepInterval = t.optional(t.numberPositive),

		value = t.number,

		valueChanged = t.callback,

		disabled = t.optional(t.boolean),

		width = t.optional(t.UDim),

		AnchorPoint = t.optional(t.Vector2),

		LayoutOrder = t.optional(t.integer),

		Position = t.optional(t.UDim2),

		canCaptureFocus = t.optional(t.boolean),

		isMenuOpen = t.optional(t.boolean),

		sliderDotRef = t.optional(t.table),

		onSelectionLost = t.callback,

		onSelectionGained = t.callback,
	}),
	function(data)
		if data.min > data.max then
			return false, "min must be less than or equal to max"
		end

		if data.value > data.max or data.value < data.min then
			return false, "value must be within min and max"
		end

		return true
	end
)

function SliderWithInput:init()
	self.textBoxRef = Roact.createRef()

	self.state = { textEntryMode = false }
end

function SliderWithInput:renderFocusHandler()
	return Roact.createElement(FocusHandler, {
		isFocused = self.props.canCaptureFocus and self.state.textEntryMode or false,

		didFocus = function()
			GuiService.CoreGuiNavigationEnabled = false

			local text = self.props.value

			ContextActionService:BindCoreAction(
				"LeaveTextEntryMode",
				function(_, userInputState)
					if userInputState == Enum.UserInputState.End then
						self:setState({ textEntryMode = false })
						local current = self.textBoxRef.current
						current.Text = text
						current:ReleaseFocus()
						return Enum.ContextActionResult.Sink
					end
					return Enum.ContextActionResult.Pass
				end,
				false,
				Enum.KeyCode.ButtonB
			)
		end,

		didBlur = function()
			GuiService.CoreGuiNavigationEnabled = true
			ContextActionService:UnbindCoreAction("LeaveTextEntryMode")
		end,
	}) or nil
end

function SliderWithInput:renderWithSelectionCursor(callback)
	local props = self.props
	local joined = Cryo.Dictionary.join(props, {
		width = UDim.new(1, -80),
		LayoutOrder = Cryo.None,
		Position = Cryo.None,
		AnchorPoint = Cryo.None,
		keyboardInputStepInterval = Cryo.None,
		NextSelectionRight = self.textBoxRef,
	})

	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(props.width.Scale, props.width.Offset, 0, 36),
		Position = props.Position,
		LayoutOrder = props.LayoutOrder,
	}, {
		Slider = Roact.createElement(Slider, joined),
		TextContainer = withFoundationOrUIBloxStyle(function(tokens)
			return {
				Tokens = tokens,
				Theme = {
					TextMuted = {
						Color = tokens.Color.Content.Muted.Color3,
						Transparency = tokens.Color.Content.Muted.Transparency,
					},
					TextDefault = {
						Color = tokens.Color.Content.Default.Color3,
						Transparency = tokens.Color.Content.Default.Transparency,
					},
					BackgroundUIContrast = {
						Color = tokens.Color.OverMedia.OverMedia_0.Color3,
						Transparency = tokens.Color.OverMedia.OverMedia_0.Transparency,
					},
				},
				Font = {
					BaseSize = 1,
					Body = {
						Font = tokens.Typography.BodyLarge.Font,
						RelativeSize = tokens.Typography.BodyLarge.FontSize,
						RelativeMinSize = tokens.Typography.BodyLarge.FontSize,
					},
				},
			}
		end, function(props2)
			local v2 = props.disabled and props2.Theme.TextMuted or props2.Theme.TextDefault

			return Roact.createElement(AssetImage.Label, {
				BackgroundTransparency = 1,
				imageKey = "RoundedRect",
				ImageTransparency = props2.Theme.BackgroundUIContrast.Transparency,
				ImageColor3 = props2.Theme.BackgroundUIContrast.Color,
				Size = UDim2.new(0, 64, 0, 36),
				Position = UDim2.new(1, 0, 0.5, 0),
				AnchorPoint = Vector2.new(1, 0.5),
			}, {
				FocusHandler = self:renderFocusHandler(),
				Box = Roact.createElement("TextBox", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 1, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					FontFace = normalizeFontFace(props2.Tokens.Typography.BodyLarge.Font),
					TextScaled = true,
					ClearTextOnFocus = false,
					TextEditable = not props.disabled,
					TextColor3 = v2.Color,
					TextTransparency = v2.Transparency,
					Text = tostring(props.value),
					NextSelectionLeft = self.props.sliderDotRef,
					SelectionImageObject = callback(v.InputFields),
					[Roact.Event.SelectionLost] = self.props.onSelectionLost,
					[Roact.Event.SelectionGained] = self.props.onSelectionGained,
					[Roact.Ref] = self.textBoxRef,
					[Roact.Event.Focused] = props.disabled and function(textBox)
						textBox:ReleaseFocus(false)
					end or function()
						self:setState({ textEntryMode = true })
					end,
					[Roact.Event.FocusLost] = function(guiObject, _)
						self:setState({ textEntryMode = false })

						local number = tonumber(guiObject.Text)
						if number ~= props.value then
							if number == nil then
								guiObject.Text = tostring(props.value)
								return
							end

							local stepInterval = props.stepInterval
							if props.keyboardInputStepInterval then
								stepInterval = props.keyboardInputStepInterval
							end

							local clamped = math.clamp(
								math.floor(number / stepInterval + 0.5) * stepInterval,
								props.min,
								props.max
							)

							guiObject.Text = tostring(clamped)

							if clamped ~= props.value then
								props.valueChanged(clamped)
							end
						end
					end,
				}, {
					TextSizeConstraint = Roact.createElement("UITextSizeConstraint", {
						MinTextSize = props2.Font.Body.RelativeMinSize * props2.Font.BaseSize,
						MaxTextSize = props2.Font.Body.RelativeSize * props2.Font.BaseSize,
					}),
				}),
			})
		end),
		UserInputConnection = not props.disabled and Roact.createElement(ExternalEventConnection, {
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
					local clamped = math.clamp(
						math.floor((props.value + props.stepInterval * v) / props.stepInterval + 0.5)
							* props.stepInterval,
						props.min,
						props.max
					)

					if clamped ~= props.value then
						props.valueChanged(clamped)
					end
				end
			end,
		}),
	})
end

function SliderWithInput:render()
	return fn(function(callback)
		return self:renderWithSelectionCursor(callback)
	end)
end

return SliderWithInput