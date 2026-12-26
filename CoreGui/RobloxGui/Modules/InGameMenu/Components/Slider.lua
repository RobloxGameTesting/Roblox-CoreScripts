local UserInputService = game:GetService("UserInputService")
local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local UIBlox = InGameMenuDependencies.UIBlox
local t = InGameMenuDependencies.t
local Otter = InGameMenuDependencies.Otter

local FocusHandler = require(script.Parent.Connection.FocusHandler)

local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle
local Foundation = require(CorePackages.Packages.Foundation)
local FFlagCoreUiMigrateUIBloxToFoundation = require(CorePackages.Workspace.Packages.SharedFlags).FFlagCoreUiMigrateUIBloxToFoundation

local fn = if FFlagCoreUiMigrateUIBloxToFoundation
	then Foundation.UNSTABLE.withCursorMigration
	else UIBlox.App.SelectionImage.withSelectionCursorProvider

local v =
	if FFlagCoreUiMigrateUIBloxToFoundation then Foundation.Enums.CursorType else UIBlox.App.SelectionImage.CursorKind

local parent = script.Parent.Parent

local divideTransparency = require(parent.Utility.divideTransparency)

local AssetImage = require(script.Parent.AssetImage)

local ImageSetButton = UIBlox.Core.ImageSet.ImageSetButton

local v2 = { frequency = 5 }

local function isGamepad(lastInputType): boolean
	return lastInputType == Enum.UserInputType.Gamepad1
		or lastInputType == Enum.UserInputType.Gamepad2
		or lastInputType == Enum.UserInputType.Gamepad3
		or lastInputType == Enum.UserInputType.Gamepad4
		or lastInputType == Enum.UserInputType.Gamepad5
		or lastInputType == Enum.UserInputType.Gamepad6
		or lastInputType == Enum.UserInputType.Gamepad7
		or lastInputType == Enum.UserInputType.Gamepad8
end

local dict = {}
local function getInputObjects()
	local lastInputType = UserInputService:GetLastInputType()

	if not isGamepad(lastInputType) then
		return nil
	end

	if dict[lastInputType] == nil then
		local gamepadState = UserInputService:GetGamepadState(lastInputType)
		local statesByKeyCode = {}

		for _, state in ipairs(gamepadState) do
			statesByKeyCode[state.KeyCode] = state
		end

		dict[lastInputType] = statesByKeyCode
	end

	return dict[lastInputType]
end

local Slider = Roact.PureComponent:extend("Slider")
Slider.validateProps = t.intersection(
	t.strictInterface({
		min = t.number,

		max = t.number,

		stepInterval = t.numberPositive,

		value = t.number,

		valueChanged = t.callback,

		disabled = t.optional(t.boolean),

		width = t.optional(t.UDim),

		AnchorPoint = t.optional(t.Vector2),

		LayoutOrder = t.optional(t.integer),

		Position = t.optional(t.UDim2),

		canCaptureFocus = t.optional(t.boolean),

		isMenuOpen = t.optional(t.boolean),

		onSelectionLost = t.optional(t.callback),

		onSelectionGained = t.optional(t.callback),

		NextSelectionRight = t.optional(t.table),

		sliderDotRef = t.optional(t.union(t.callback, t.table)),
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

Slider.defaultProps = {
	width = UDim.new(1, 0),
	disabled = false,
}

function Slider:init()
	self.state = {
		dragging = false,
		hovering = false,
		entryMode = false,
	}

	self.totalMoveTime = 0
	self.isFirstMove = true
	self.unhandledTime = 0

	self.rootButtonRef = Roact.createRef()
	self.hoverRef = Roact.createRef()

	self.hoverMotor = Otter.createSingleMotor(0)
	self.hoverMotor:onStep(function(p)
		local current = self.hoverRef.current
		if current ~= nil then
			current.Size = UDim2.new(0, p, 0, p)
		end
	end)

	function self.onInputBegan(_, input)
		if self.props.disabled then
			return
		end

		local userInputType = input.UserInputType

		if userInputType ~= Enum.UserInputType.MouseButton1 and userInputType ~= Enum.UserInputType.Touch then
			return
		end

		local x = input.Position.X
		self:processDrag(x)
		self:startListeningForDrag()
	end
end

function Slider:renderFocusHandler()
	return Roact.createElement(FocusHandler, {
		isFocused = self.state.entryMode and self.props.canCaptureFocus,

		didFocus = function()
			GuiService.CoreGuiNavigationEnabled = false

			self.joystickListener = RunService.Heartbeat:Connect(function(dt)
				self:onMoveStep(dt, getInputObjects())
			end)

			local value = self.props.value

			ContextActionService:BindCoreAction(
				"LeaveEntryMode",
				function(_, userInputState)
					if userInputState == Enum.UserInputState.End then
						self:setState({ entryMode = false })
						self.props.valueChanged(value)
						return Enum.ContextActionResult.Sink
					end
					return Enum.ContextActionResult.Pass
				end,
				false,
				Enum.KeyCode.ButtonB
			)
		end,

		didBlur = function()
			self.joystickListener:Disconnect()
			GuiService.CoreGuiNavigationEnabled = true
			ContextActionService:UnbindCoreAction("LeaveEntryMode")
			self:setState({ entryMode = false })
		end,
	}) or nil
end

function Slider:renderWithSelectionCursor(callback)
	local min = self.props.min
	local max = self.props.max

	local difference = max - min
	local xScale = (self.props.value - min) / difference
	local xScale2 = math.abs(xScale)
	local xScale3 = xScale / 2

	local canCaptureFocus = self.state.entryMode and self.props.canCaptureFocus

	return withFoundationOrUIBloxStyle(function(p)
		return {
			Theme = {
				UIMuted = {
					Color = p.Color.Shift.Shift_100.Color3,
					Transparency = p.Color.Shift.Shift_100.Transparency,
				},
				ContextualPrimaryDefault = {
					Color = p.Color.ActionEmphasis.Background.Color3,
					Transparency = p.Color.ActionEmphasis.Background.Transparency,
				},
			},
		}
	end, function(p)
		return Roact.createElement(ImageSetButton, {
			AnchorPoint = self.props.AnchorPoint,
			BackgroundTransparency = 1,
			Image = "",
			LayoutOrder = self.props.LayoutOrder,
			Position = self.props.Position,
			Size = UDim2.new(self.props.width.Scale, self.props.width.Offset, 0, 36),
			[Roact.Ref] = self.rootButtonRef,
			[Roact.Event.InputBegan] = self.onInputBegan,
			Selectable = false,
		}, {
			FocusHandler = self:renderFocusHandler(),
			Gutter = Roact.createElement(AssetImage.Label, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				imageKey = "SliderCircle",
				ImageColor3 = p.Theme.UIMuted.Color,
				ImageTransparency = p.Theme.UIMuted.Transparency,
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Size = UDim2.new(1, 0, 0, 4),
			}, {
				FilledGutter = Roact.createElement(AssetImage.Label, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					imageKey = "SliderCircle",
					ImageColor3 = p.Theme.ContextualPrimaryDefault.Color,
					ImageTransparency = divideTransparency(
						p.Theme.ContextualPrimaryDefault.Transparency,
						if self.props.disabled then 2 else 1
					),
					Position = UDim2.new(xScale3, 0, 0.5, 0),
					Size = UDim2.new(xScale2, 0, 1, 0),
				}),
			}),
			DotTrack = Roact.createElement("Frame", {
				Size = UDim2.new(1, -12, 1, 0),
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				ZIndex = 4,
				Selectable = false,
			}, {
				Dot = Roact.createElement(AssetImage.Button, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					imageKey = "SliderButton",
					Position = UDim2.new(xScale, 0, 0.5, 0),
					Size = UDim2.new(0, 42, 0, 42),
					ImageTransparency = if self.props.disabled then 0.5 else 0,
					ZIndex = 2,
					SelectionImageObject = callback(
						canCaptureFocus and v.SelectedKnob or v.UnselectedKnob
					),
					[Roact.Event.Activated] = function(_, input)
						if input.KeyCode == Enum.KeyCode.ButtonA then
							self:setState({
								entryMode = not self.state.entryMode,
							})
						end
					end,
					[Roact.Event.InputBegan] = function(p, input)
						if self.props.disabled then
							return
						end

						if input.UserInputType == Enum.UserInputType.MouseMovement then
							self:setState({ hovering = true })
						else
							self.onInputBegan(p, input)
						end
					end,
					[Roact.Event.InputEnded] = function(_, input)
						if self.props.disabled then
							return
						end

						if input.UserInputType == Enum.UserInputType.MouseMovement then
							self:setState({ hovering = false })
						end
					end,
					[Roact.Ref] = self.props.sliderDotRef,
					[Roact.Event.SelectionLost] = self.props.onSelectionLost,
					[Roact.Event.SelectionGained] = self.props.onSelectionGained,
					NextSelectionRight = self.props.NextSelectionRight,
				}),
				HoverOverlay = Roact.createElement(AssetImage.Label, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					imageKey = "SliderHover",
					Position = UDim2.new(xScale, 0, 0.5, 0),
					Size = UDim2.new(0, 0, 0, 0),
					[Roact.Ref] = self.hoverRef,
				}),
			}),
		})
	end)
end

function Slider:render()
	return fn(function(callback)
		return self:renderWithSelectionCursor(callback)
	end)
end

function Slider:didMount()
	local current = self.rootButtonRef.current

	local ancestryChangedConnection
	ancestryChangedConnection = current.AncestryChanged:Connect(function()
		if not current:IsDescendantOf(game) then
			return
		end

		ancestryChangedConnection:Disconnect()

		self.canUseUserInputService = current:FindFirstAncestorWhichIsA("PluginGui") == nil
	end)

	self.hoverMotor:start()
end

function Slider:didUpdate()
	if self.props.disabled then
		self:stopListeningForDrag()
	end

	local v = 0
	if not self.props.disabled and (self.state.dragging or self.state.hovering) then
		v = 42
	end

	self.hoverMotor:setGoal(Otter.spring(v, v2))
end

function Slider:willUnmount()
	self.hoverMotor:stop()
	self:disconnectDragEvents()
end

function Slider:startListeningForDrag()
	local current = self.rootButtonRef.current
	if current == nil then
		return
	end

	if self.state.dragging then
		return
	end

	if self.canUseUserInputService then
		self.moveConnection = UserInputService.InputChanged:Connect(function(input)
			if not self.state.dragging then
				return
			end

			local userInputType = input.UserInputType

			if userInputType ~= Enum.UserInputType.MouseMovement and userInputType ~= Enum.UserInputType.Touch then
				return
			end

			if input.UserInputState ~= Enum.UserInputState.Change then
				return
			end

			self:processDrag(input.Position.X)
		end)

		self.releaseConnection = UserInputService.InputEnded:Connect(function(input)
			local userInputType = input.UserInputType
			if userInputType ~= Enum.UserInputType.MouseButton1 and userInputType ~= Enum.UserInputType.Touch then
				return
			end

			self:stopListeningForDrag()
			self:processDrag(input.Position.X)
		end)

		self.focusLostConnection = UserInputService.WindowFocusReleased:Connect(function()
			self:stopListeningForDrag()
		end)
	else
		local pluginGui = current:FindFirstAncestorWhichIsA("PluginGui")

		local sliderPluginGuiInputCapturer = Instance.new("ImageButton")
		sliderPluginGuiInputCapturer.BackgroundTransparency = 1
		sliderPluginGuiInputCapturer.Image = ""
		sliderPluginGuiInputCapturer.Name = "SliderPluginGuiInputCapturer"
		sliderPluginGuiInputCapturer.Size = UDim2.new(1, 0, 1, 0)
		sliderPluginGuiInputCapturer.ZIndex = 100_000
		self.moveConnection = sliderPluginGuiInputCapturer.MouseMoved:Connect(function(x)
			self:processDrag(x)
		end)

		self.releaseConnection = sliderPluginGuiInputCapturer.MouseButton1Up:Connect(function(x)
			self:stopListeningForDrag()
			self:processDrag(x)
		end)

		self.focusLostConnection = sliderPluginGuiInputCapturer.MouseLeave:Connect(function(x)
			self:stopListeningForDrag()
			self:processDrag(x)
		end)

		sliderPluginGuiInputCapturer.Parent = pluginGui
		self.inputCapturerButton = sliderPluginGuiInputCapturer
	end

	self:setState({ dragging = true })
end

function Slider:processDrag(x)
	local current = self.rootButtonRef.current
	if current == nil then
		return
	end

	local min = self.props.min
	local max = self.props.max
	local stepInterval = self.props.stepInterval

	local x2 = current.AbsoluteSize.X
	local value = x - current.AbsolutePosition.X
	local clamped = math.clamp(value, 0, x2)
	local sum = clamped / x2 * (max - min) + min
	local product = math.floor(sum / stepInterval + 0.5) * stepInterval

	if product ~= self.props.value then
		self.props.valueChanged(product)
	end
end

function Slider:disconnectDragEvents()
	if self.moveConnection ~= nil then
		self.moveConnection:Disconnect()
		self.moveConnection = nil
	end

	if self.releaseConnection ~= nil then
		self.releaseConnection:Disconnect()
		self.releaseConnection = nil
	end

	if self.focusLostConnection ~= nil then
		self.focusLostConnection:Disconnect()
		self.focusLostConnection = nil
	end

	if self.inputCapturerButton ~= nil then
		self.inputCapturerButton:Destroy()
		self.inputCapturerButton = nil
	end
end

function Slider:stopListeningForDrag()
	if not self.state.dragging then
		return
	end

	self:disconnectDragEvents()

	self:setState({ dragging = false })
end

function Slider:processGamepadInput(p, p2)
	local product = self.props.stepInterval * p
	local v = self.props.value

	v = math.max(math.min(v + product * p2, self.props.max), self.props.min)

	if v ~= self.props.value then
		self.props.valueChanged(v)
	end
end

function Slider:onMoveStep(dt, inputObjects)
	local position = inputObjects[Enum.KeyCode.Thumbstick1].Position
	local flag = position.Magnitude > 0.2
	local v = 0

	self.totalMoveTime += dt
	local v3, v4, v5

	if flag then
		v4 = if position.x > 0 then 1 else -1
		v3 = 0.2
		v5 = 12
	else
		local v6 = if inputObjects[Enum.KeyCode.DPadLeft].UserInputState == Enum.UserInputState.Begin then -1 else 0
		local v7 = if inputObjects[Enum.KeyCode.DPadRight].UserInputState == Enum.UserInputState.Begin then 1 else 0

		v4 = v6 + v7
		v3 = 0.5
		v5 = 8
	end

	if v4 ~= 0 then
		if self.isFirstMove then
			self.isFirstMove = false
			self.totalMoveTime = 0
			self.unhandledTime = 0
			v = 1
		elseif v3 < self.totalMoveTime then
			local clamped = math.max(v3 - self.totalMoveTime - dt, 0)
			local sum = dt - clamped + self.unhandledTime
			v = math.floor(v5 * sum)

			self.unhandledTime = sum - v / v5
		else
			v = 0
			self.unhandledTime = 0
		end
	else
		self.totalMoveTime = 0
		self.isFirstMove = true
	end

	if v > 0 then
		self:processGamepadInput(v4, v)
	end
end

function Slider.getDerivedStateFromProps(props)
	if not props.isMenuOpen then
		return { entryMode = false }
	end

	return nil
end

return Slider