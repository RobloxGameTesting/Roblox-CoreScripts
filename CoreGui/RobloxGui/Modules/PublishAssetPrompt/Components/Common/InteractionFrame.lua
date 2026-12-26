local CorePackages = game:GetService("CorePackages")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Cryo = require(CorePackages.Packages.Cryo)
local Roact = require(CorePackages.Packages.Roact)
local t = require(CorePackages.Packages.t)

local function splitInputType(input): (boolean, boolean, boolean, boolean) -- 3 equivalent calls inferred from this helper
	local isTouch = input.UserInputType == Enum.UserInputType.Touch
	local isMouseButton1 = input.UserInputType == Enum.UserInputType.MouseButton1
	local isMouseButton2 = input.UserInputType == Enum.UserInputType.MouseButton2
	local v = isMouseButton1 or isMouseButton2

	return isTouch, v, isMouseButton1, isMouseButton2
end

local InteractionFrame = Roact.PureComponent:extend("InteractionFrame")

InteractionFrame.defaultProps = { Visible = true }

InteractionFrame.validateProps = t.interface({
	panByPixels = t.callback,
	rotateByPixels = t.callback,
	setAngularVelocityByPixels = t.callback,
	zoomToPoint = t.callback,
	doubleTap = t.optional(t.callback),
	Size = t.optional(t.UDim2),
	Position = t.optional(t.UDim2),
	Visible = t.optional(t.boolean),
	ZIndex = t.optional(t.number),
})

function InteractionFrame:disconnectEvents()
	self.inputChangedConnection:Disconnect()
	self.inputEndedConnection:Disconnect()
	self.renderSteppedConnection:Disconnect()
	self.inputChangedConnection = nil
	self.inputEndedConnection = nil
	self.renderSteppedConnection = nil
end

function InteractionFrame:getActiveInput(input)
	local isTouch, result = splitInputType(input) -- inferred equivalent call
	local isMouseMovement = input.UserInputType == Enum.UserInputType.MouseMovement
	local v = isMouseMovement or result

	if not v and not isTouch then
		return
	end

	local input2
	if v then
		input2 = self.activeMouseInput
	elseif isTouch then
		input2 = self.activeTouchInputs[input]
	end

	return input2
end

function InteractionFrame:removeActivePointerInput(input, flag)
	if flag then
		local flag2 = not (UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))

		if flag2 then
			self.activeMouseInput = nil
		else
			return
		end
	else
		self.activeTouchInputs[input] = nil
		self.numActiveTouchInputs -= 1
	end
	self.numActiveInputs -= 1

	if self.numActiveInputs == 0 then
		self:disconnectEvents()
	end
end

function InteractionFrame:handleDoubleTap(p, lastPrimaryPointerInputBeganTime)
	if self.lastPrimaryPointerInputBeganPosition then
		local offset = self.lastPrimaryPointerInputBeganPosition - p.Position
		local difference = lastPrimaryPointerInputBeganTime - self.lastPrimaryPointerInputBeganTime

		if self.props.doubleTap and offset.Magnitude < 30 and difference < 0.25 then
			self.props.doubleTap()
		end
	end

	self.lastPrimaryPointerInputBeganPosition = p.Position
	self.lastPrimaryPointerInputBeganTime = lastPrimaryPointerInputBeganTime
end

function InteractionFrame:addActivePointerInput(input, flag, lastTime)
	if self:getActiveInput(input) then
		return
	end

	local activeMouseInput = {
		lastPosition = input.Position,
		lastTime = lastTime,
	}

	if flag then
		self.activeMouseInput = activeMouseInput
	else
		self.activeTouchInputs[input] = Cryo.Dictionary.join(activeMouseInput, {
			lastDeltaTime = 0,
			lastDeltaPosition = Vector3.zero,
		})
		self.numActiveTouchInputs += 1
	end
	self.numActiveInputs += 1

	if self.numActiveInputs == 1 then
		self.props.setAngularVelocityByPixels(0)
		self.inputChangedConnection = UserInputService.InputChanged:Connect(self.onInputChanged)
		self.inputEndedConnection = UserInputService.InputEnded:Connect(self.onInputEnded)
		self.renderSteppedConnection = RunService.RenderStepped:Connect(self.setInputNotChanged)
	end
end

function InteractionFrame:init()
	self.inputChangedConnection = nil
	self.inputEndedConnection = nil

	self.lastPinchDistance = 1
	self.lastPanTime = 0
	self.lastPrimaryPointerInputBeganTime = 0
	self.lastPrimaryPointerInputBeganPosition = nil

	self.activeTouchInputs = {}
	self.numActiveTouchInputs = 0
	self.activeMouseInput = nil

	self.numActiveInputs = 0

	function self.handleScroll(_, input)
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			local v = -input.Position.Z
			self.props.zoomToPoint(v, UserInputService:GetMouseLocation())
		end
	end

	function self.setInputNotChanged(_)
		for _, activeTouchInput in self.activeTouchInputs do
			activeTouchInput.changedThisFrame = false
		end
	end

	function self.onInputChanged(input, _)
		local isMouseMovement = input.UserInputType == Enum.UserInputType.MouseMovement
		local isTouch = input.UserInputType == Enum.UserInputType.Touch
		local v = isMouseMovement or isTouch

		if not v then
			return
		end

		local activeInput = self:getActiveInput(input)
		if not activeInput then
			return
		end

		local now = tick()
		local lastDeltaTime = now - activeInput.lastTime
		local offset = input.Position - activeInput.lastPosition
		local product = Vector2.new(offset.X, offset.Y) * Vector2.new(-1, 1)

		local isMouseButtonPressed = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
		local isMouseButtonPressed2 = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)

		local flag = now - self.lastPanTime > 0.1
		if (isMouseMovement and isMouseButtonPressed or isTouch and self.numActiveTouchInputs == 1) and flag then
			self.props.rotateByPixels(-product)
		end

		if isMouseMovement and isMouseButtonPressed2 or isTouch and self.numActiveTouchInputs == 2 then
			local ratio = product / self.numActiveInputs
			self.props.panByPixels(ratio)
			self.lastPanTime = now
		end

		activeInput.lastPosition = input.Position
		activeInput.lastTime = now

		if isTouch then
			if activeInput.changedThisFrame then
				activeInput.lastDeltaPosition = offset + activeInput.lastDeltaPosition
				activeInput.lastDeltaTime = lastDeltaTime + activeInput.lastDeltaTime
			else
				activeInput.lastDeltaPosition = offset
				activeInput.lastDeltaTime = lastDeltaTime
				activeInput.changedThisFrame = true
			end
		end
	end

	function self.onInputEnded(input, _)
		local isTouch, v, isMouseButton1 = splitInputType(input) -- inferred equivalent call

		if not isTouch and not v then
			return
		end

		local activeInput = self:getActiveInput(input)
		if not activeInput then
			return
		end

		local now = tick()
		local elapsed = now - self.lastPanTime
		local changedThisFrame = isTouch and activeInput.changedThisFrame
		local flag = self.numActiveInputs == 1 and elapsed > 0.1

		if (changedThisFrame or isMouseButton1) and flag then
			local v2, v3

			if isMouseButton1 then
				v2 = input.Position - activeInput.lastPosition
				v3 = now - activeInput.lastTime
			else
				v2 = activeInput.lastDeltaPosition
				v3 = activeInput.lastDeltaTime
			end

			self.props.setAngularVelocityByPixels(v2.X / v3)
		end

		self:removeActivePointerInput(input, v)
	end

	function self.onInputBegan(input, p)
		self.handleScroll(input, p)
		local isTouch, v, isMouseButton1 = splitInputType(p) -- inferred equivalent call

		if not isTouch and not v then
			return
		end

		local now = tick()

		if isTouch or isMouseButton1 then
			self:handleDoubleTap(p, now)
		end

		self:addActivePointerInput(p, v, now)
	end

	function self.onTouchPinch(_, list, _, _, userInputState)
		if list[2] == nil then
			return
		end

		if userInputState == Enum.UserInputState.Begin then
			self.lastPinchDistance = (list[1] - list[2]).Magnitude
			return
		end

		local distance = (list[1] - list[2]).Magnitude
		local difference = distance - self.lastPinchDistance
		self.lastPinchDistance = distance
		self.props.zoomToPoint(difference * -0.05, (list[1] + list[2]) / 2)
	end
end

function InteractionFrame:willUnmount()
	if self.inputChangedConnection then
		self:disconnectEvents()
	end
end

function InteractionFrame:render()
	local visible = self.props.Visible

	local size = self.props.Size or UDim2.new(1, 0, 1, 0)
	local position = self.props.Position
	local zIndex = self.props.ZIndex

	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = size,
		Position = position,
		ZIndex = zIndex,
		Visible = visible,
		Active = true,

		[Roact.Event.InputBegan] = self.onInputBegan,
		[Roact.Event.InputChanged] = self.handleScroll,
		[Roact.Event.TouchPinch] = self.onTouchPinch,
	}, self.props[Roact.Children])
end

return InteractionFrame