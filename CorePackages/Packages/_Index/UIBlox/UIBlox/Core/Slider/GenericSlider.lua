local UserInputService = game:GetService("UserInputService")

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local Cryo = require(parent4.Cryo)
local t = require(parent4.t)
local RoactGamepad = require(parent4.RoactGamepad)
local ImageSetComponent = require(parent2.ImageSet.ImageSetComponent)

local useCursorByType = require(parent3.App.SelectionCursor.useCursorByType)
local CursorType = require(parent3.App.SelectionCursor.CursorType)
local lerp = require(parent3.Utility.lerp)
local withSelectionCursorProvider = require(parent3.App.SelectionImage.withSelectionCursorProvider)

local GenericSlider = Roact.PureComponent:extend("GenericSlider")

GenericSlider.validateProps = t.strictInterface({
	lowerValue = t.number,

	upperValue = t.optional(t.number),
	min = t.number,
	max = t.number,
	stepInterval = t.numberPositive,
	isDisabled = t.optional(t.boolean),

	onValueChanged = t.callback,

	onDragStartLower = t.optional(t.callback),

	onDragStartUpper = t.optional(t.callback),
	onDragEnd = t.optional(t.callback),

	trackImage = t.union(t.string, t.table),

	trackColor = t.union(t.Color3, t.table),
	trackTransparency = t.union(t.number, t.table),
	trackSliceCenter = t.optional(t.Rect),

	trackFillImage = t.union(t.string, t.table),
	trackFillColor = t.union(t.Color3, t.table),
	trackFillTransparency = t.union(t.number, t.table),
	trackFillSliceCenter = t.optional(t.Rect),

	knobImage = t.union(t.string, t.table),

	knobColorLower = t.union(t.Color3, t.table),

	knobColorUpper = t.optional(t.union(t.Color3, t.table)),
	knobTransparency = t.union(t.number, t.table),

	knobImagePadding = t.optional(t.numberMin(0)),

	knobShadowImage = t.union(t.string, t.table),

	knobShadowTransparencyLower = t.union(t.number, t.table),

	knobShadowTransparencyUpper = t.optional(t.union(t.number, t.table)),

	width = t.optional(t.UDim),
	position = t.optional(t.UDim2),
	anchorPoint = t.optional(t.Vector2),
	layoutOrder = t.optional(t.integer),

	imageButtonRef = t.optional(t.table),
	NextSelectionUp = t.optional(t.table),
	NextSelectionDown = t.optional(t.table),
	focusController = t.optional(t.table),

	containerRef = t.optional(t.table),

	customTrack = t.optional(t.table),
	customKnobHeight = t.optional(t.number),
	customKnobBorderColor = t.optional(t.Color3),
	customKnobBorderSize = t.optional(t.number),

	selectedCursor = t.table,
	unselectedCursor = t.table,
})

GenericSlider.defaultProps = {
	width = UDim.new(1, 0),
	knobImagePadding = 0,
	customKnobBorderColor = Color3.new(0, 0, 0),
}

function GenericSlider:init()
	self.rootRef = self.props.imageButtonRef or Roact.createRef()
	self.lowerKnobRef = Roact.createRef()
	self.upperKnobRef = Roact.createRef()
	self.moveDirection = 0

	self.lowerKnobDrag = false
	self.upperKnobDrag = false
	self.totalMoveTime = 0
	self.isFirstMove = true
	self.unhandledTime = 0

	self.state = { lowerKnobIsSelected = false, upperKnobIsSelected = false }
end

function GenericSlider:getKnobVisibleHeight()
	if self.props.customKnobHeight then
		local v = (44 - self.props.knobImagePadding * 2) / 44
		return v * self.props.customKnobHeight
	end
	return 44 - self.props.knobImagePadding * 2
end

function GenericSlider:getKnobHeight()
	if self.props.customKnobHeight then
		local v = 44 / (44 - self.props.knobImagePadding * 2)
		return v * self.props.customKnobHeight
	end

	return 44
end

function GenericSlider:onMoveStep(dict, dt)
	if not self.state.lowerKnobIsSelected and not self.state.upperKnobIsSelected then
		return
	end

	local position = dict[Enum.KeyCode.Thumbstick1].Position
	local flag = position.Magnitude > 0.2
	local v = 0

	self.totalMoveTime += dt
	local v2, v3, v4

	if flag then
		v3 = if position.x > 0 then 1 else -1
		v2 = 0.2
		v4 = 12
	else
		local v5 = if dict[Enum.KeyCode.DPadLeft].UserInputState == Enum.UserInputState.Begin then -1 else 0
		local v6 = if dict[Enum.KeyCode.DPadRight].UserInputState == Enum.UserInputState.Begin then 1 else 0

		v3 = v5 + v6
		v2 = 0.5
		v4 = 8
	end

	if v3 ~= 0 then
		if self.isFirstMove then
			self.isFirstMove = false
			self.totalMoveTime = 0
			self.unhandledTime = 0
			v = 1
		elseif v2 < self.totalMoveTime then
			local clamped = math.max(v2 - self.totalMoveTime - dt, 0)
			local sum = dt - clamped + self.unhandledTime
			v = math.floor(v4 * sum)

			self.unhandledTime = sum - v / v4
		else
			v = 0
			self.unhandledTime = 0
		end
	else
		self.totalMoveTime = 0
		self.isFirstMove = true
	end

	if v > 0 then
		self:processGamepadInput(v3, v)
	end
end

function GenericSlider:processGamepadInput(input, p)
	if self:hasTwoKnobs() then
		self:processTwoKnobGamepadInput(input, p)
	else
		self:processOneKnobGamepadInput(input, p)
	end
end

function GenericSlider:processTwoKnobGamepadInput(p, p2)
	local product = self.props.stepInterval * p
	local lowerValue = self.props.lowerValue
	local upperValue = self.props.upperValue

	if lowerValue == upperValue and not self.state.processingGamepad then
		if self.state.lowerKnobIsSelected and p == 1 and lowerValue ~= self.props.max then
			self:setState({
				lowerKnobIsSelected = false,
				upperKnobIsSelected = true,
				processingGamepad = true,
			})
			self.props.focusController.moveFocusTo(self.upperKnobRef)
		elseif self.state.upperKnobIsSelected and p == -1 and upperValue ~= self.props.min then
			self:setState({
				lowerKnobIsSelected = true,
				upperKnobIsSelected = false,
				processingGamepad = true,
			})
			self.props.focusController.moveFocusTo(self.lowerKnobRef)
		end
	elseif not self.state.processingGamepad then
		self:setState({ processingGamepad = true })
	end

	if self.state.lowerKnobIsSelected then
		local max = math.max(math.min(lowerValue + product * p2, self.props.max), self.props.min)
		if upperValue >= max then
			lowerValue = max
		else
			lowerValue = upperValue
		end
	elseif self.state.upperKnobIsSelected then
		local max = math.max(math.min(upperValue + product * p2, self.props.max), self.props.min)
		if lowerValue <= max then
			upperValue = max
		else
			upperValue = lowerValue
		end
	end

	if upperValue ~= self.props.upperValue or lowerValue ~= self.props.lowerValue then
		self.props.onValueChanged(lowerValue, upperValue)
	end
end

function GenericSlider:processOneKnobGamepadInput(p, p2)
	local product = self.props.stepInterval * p
	local lowerValue = self.props.lowerValue

	if self.state.lowerKnobIsSelected then
		lowerValue = math.max(math.min(lowerValue + product * p2, self.props.max), self.props.min)
	end

	if lowerValue ~= self.props.lowerValue then
		self.props.onValueChanged(lowerValue)
	end
end

function GenericSlider:renderTrack(size, twoKnobs, xScale)
	if self.props.customTrack then
		return self.props.customTrack
	end
	return Roact.createElement(ImageSetComponent.Label, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		ImageColor3 = self.props.trackColor,
		ImageTransparency = self.props.trackTransparency,
		Image = self.props.trackImage,
		Size = UDim2.new(1, 0, 0, 4),
		Position = UDim2.fromScale(0.5, 0.5),
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = self.props.trackSliceCenter,
	}, {
		TrackFill = Roact.createElement(ImageSetComponent.Label, {
			BackgroundTransparency = 1,
			ImageColor3 = self.props.trackFillColor,
			ImageTransparency = self.props.trackFillTransparency,
			Image = self.props.trackFillImage,
			Size = size,
			Position = twoKnobs and UDim2.new(xScale, 0, 0, 0) or UDim2.new(0, 0, 0, 0),
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = self.props.trackFillSliceCenter,
		}),
	})
end

function GenericSlider:wrapKnobWithBorder(knobContent, position)
	local height = if self.props.customKnobHeight then self.props.customKnobHeight else self:getKnobVisibleHeight()

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(height, height),
		Position = position,
		BackgroundColor3 = self.props.customKnobBorderColor,
		ZIndex = 3,
	}, {
		UICorner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
		KnobContent = knobContent,
	})
end

function GenericSlider:renderUpperKnob(udim, lowerKnobIsSelected, twoKnobs, _)
	if not twoKnobs then
		return nil
	end

	local knobHeight = self:getKnobHeight()
	local position = udim
	if self.props.customKnobBorderSize and self.props.customKnobBorderSize > 0 then
		knobHeight -= 2 * (self.props.customKnobBorderSize + 2)
		position = UDim2.fromScale(0.5, 0.5)
	end

	local element = Roact.createElement(RoactGamepad.Focusable[ImageSetComponent.Button], {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		ImageColor3 = self.props.knobColorUpper,
		ImageTransparency = self.props.knobTransparency,
		Image = self.props.knobImage,
		Size = UDim2.fromOffset(knobHeight, knobHeight),
		Position = position,
		ZIndex = 3,

		NextSelectionLeft = not lowerKnobIsSelected
			and self.props.upperValue ~= self.props.lowerValue
			and self.lowerKnobRef
			or nil,

		NextSelectionRight = lowerKnobIsSelected and self.upperKnobRef or nil,
		NextSelectionUp = lowerKnobIsSelected and self.upperKnobRef or nil,
		NextSelectionDown = lowerKnobIsSelected and self.upperKnobRef or nil,
		SelectionImageObject = lowerKnobIsSelected and self.props.selectedCursor or self.props.unselectedCursor,
		[Roact.Ref] = self.upperKnobRef,
		[Roact.Event.InputBegan] = function(_, input)
			if self.props.isDisabled then
				return
			end

			self:onInputBegan(input, true)
		end,
		inputBindings = {
			OnMoveStep = RoactGamepad.Input.onMoveStep(function(p, dt)
				self:onMoveStep(p, dt)
			end),
			SelectUpperKnob = RoactGamepad.Input.onBegin(Enum.KeyCode.ButtonA, function()
				self:setState(function(p)
					return {
						upperKnobIsSelected = not p.upperKnobIsSelected,
						processingGamepad = false,
					}
				end)
			end),
			UnselectUpperKnob = lowerKnobIsSelected and RoactGamepad.Input.onBegin(Enum.KeyCode.ButtonB, function()
				self:setState({ upperKnobIsSelected = false, processingGamepad = false })
			end) or nil,
		},
	})

	if self.props.customKnobBorderSize and self.props.customKnobBorderSize > 0 then
		return self:wrapKnobWithBorder(element, udim)
	end
	return element
end

function GenericSlider:renderLowerKnob(udim, lowerKnobIsSelected, twoKnobs, _)
	local knobHeight = self:getKnobHeight()
	local position = udim
	if self.props.customKnobBorderSize and self.props.customKnobBorderSize > 0 then
		knobHeight -= 2 * (self.props.customKnobBorderSize + 2)
		position = UDim2.fromScale(0.5, 0.5)
	end

	local element = Roact.createElement(RoactGamepad.Focusable[ImageSetComponent.Button], {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		ImageColor3 = self.props.knobColorLower,
		ImageTransparency = self.props.knobTransparency,
		Image = self.props.knobImage,
		Size = UDim2.fromOffset(knobHeight, knobHeight),
		Position = position,
		ZIndex = 3,
		inputBindings = {
			OnMoveStep = RoactGamepad.Input.onMoveStep(function(p, dt)
				self:onMoveStep(p, dt)
			end),
			SelectLowerKnob = RoactGamepad.Input.onBegin(Enum.KeyCode.ButtonA, function()
				self:setState(function(p)
					return {
						lowerKnobIsSelected = not p.lowerKnobIsSelected,
						processingGamepad = false,
					}
				end)
			end),
			UnselectLowerKnob = lowerKnobIsSelected and RoactGamepad.Input.onBegin(Enum.KeyCode.ButtonB, function()
				self:setState({ lowerKnobIsSelected = false, processingGamepad = false })
			end) or nil,
		},
		NextSelectionLeft = lowerKnobIsSelected and self.lowerKnobRef or nil,
		NextSelectionRight = twoKnobs
			and not lowerKnobIsSelected
			and self.props.upperValue ~= self.props.lowerValue
			and self.upperKnobRef
			or nil,

		NextSelectionUp = lowerKnobIsSelected and self.lowerKnobRef or nil,
		NextSelectionDown = lowerKnobIsSelected and self.lowerKnobRef or nil,
		SelectionImageObject = lowerKnobIsSelected and self.props.selectedCursor or self.props.unselectedCursor,
		[Roact.Ref] = self.lowerKnobRef,
		[Roact.Event.InputBegan] = function(_, input)
			if self.props.isDisabled then
				return
			end

			self:onInputBegan(input, true)
		end,
	})

	if self.props.customKnobBorderSize and self.props.customKnobBorderSize > 0 then
		return self:wrapKnobWithBorder(element, udim)
	end
	return element
end

function GenericSlider:renderKnobShadow(imageTransparency, position)
	return Roact.createElement(ImageSetComponent.Label, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		ImageTransparency = imageTransparency,
		Image = self.props.knobShadowImage,
		Size = UDim2.fromOffset(self:getKnobHeight(), self:getKnobHeight()),
		Position = position,
		ZIndex = 2,
	})
end

function GenericSlider:render()
	local lowerKnobIsSelected = self.state.lowerKnobIsSelected or self.state.upperKnobIsSelected
	local twoKnobs = self:hasTwoKnobs()
	local xScale = (self.props.lowerValue - self.props.min) / (self.props.max - self.props.min)
	local xScale2 = twoKnobs and (self.props.upperValue - self.props.min) / (self.props.max - self.props.min) or nil

	local knobVisibleHeight = self:getKnobVisibleHeight()
	local xOffset = lerp(knobVisibleHeight / 2, -knobVisibleHeight / 2, xScale)
	local xOffset2 = twoKnobs and lerp(knobVisibleHeight / 2, -knobVisibleHeight / 2, xScale2) or nil
	local udim = UDim2.new(xScale, xOffset, 0.5, 0)
	local udim_2 = twoKnobs and UDim2.new(xScale2, xOffset2, 0.5, 0) or nil
	local udim_3 = twoKnobs and UDim2.fromScale(xScale2 - xScale, 1) or UDim2.fromScale(xScale, 1)
	local stateLowerKnobIsSelected = self.state.lowerKnobIsSelected or self.state.upperKnobIsSelected

	return withSelectionCursorProvider(function(p)
		return Roact.createElement(RoactGamepad.Focusable[ImageSetComponent.Button], {
			BackgroundTransparency = 1,
			AnchorPoint = self.props.anchorPoint,
			Size = UDim2.new(self.props.width.Scale, self.props.width.Offset, 0, 36),
			LayoutOrder = self.props.layoutOrder,
			Position = self.props.position,
			[Roact.Event.InputBegan] = function(_, input)
				if self.props.isDisabled then
					return
				end

				self:onInputBegan(input, false)
			end,
			[Roact.Ref] = self.rootRef,

			NextSelectionLeft = stateLowerKnobIsSelected and self.rootRef or nil,
			NextSelectionRight = stateLowerKnobIsSelected and self.rootRef or nil,

			NextSelectionUp = not stateLowerKnobIsSelected and self.props.NextSelectionUp or self.rootRef,
			NextSelectionDown = not stateLowerKnobIsSelected and self.props.NextSelectionDown or self.rootRef,
			defaultChild = self.props.upperValue ~= self.props.min and self.lowerKnobRef or self.upperKnobRef or nil,
			onFocusLost = function()
				if self.state.lowerKnobIsSelected or self.state.upperKnobIsSelected then
					self:setState({ lowerKnobIsSelected = false, upperKnobIsSelected = false })
				end
			end,
		}, {
			Track = self:renderTrack(udim_3, twoKnobs, xScale),
			LowerKnob = self:renderLowerKnob(udim, lowerKnobIsSelected, twoKnobs, p),
			LowerKnobShadow = self:renderKnobShadow(self.props.knobShadowTransparencyLower, udim),
			UpperKnob = self:renderUpperKnob(udim_2, lowerKnobIsSelected, twoKnobs, p),
			UpperKnobShadow = twoKnobs and self:renderKnobShadow(self.props.knobShadowTransparencyUpper, udim_2) or nil,
		})
	end)
end

function GenericSlider:didMount()
	local current = self.rootRef.current

	local ancestryChangedConnection
	local function checkAncestry() -- 1 equivalent call inferred from this helper
		if not current:IsDescendantOf(game) then
			return
		end

		ancestryChangedConnection:Disconnect()

		self.canUseUserInputService = current:FindFirstAncestorWhichIsA("PluginGui") == nil
	end
	ancestryChangedConnection = current.AncestryChanged:Connect(checkAncestry)
	checkAncestry() -- inferred equivalent call
end

function GenericSlider:didUpdate(_, p)
	if self.props.disabled then
		self:stopListeningForDrag()
	end
	local v = p.lowerKnobIsSelected and not self.state.lowerKnobIsSelected
	local v2 = p.upperKnobIsSelected and not self.state.upperKnobIsSelected
	if self.props.onDragEnd ~= nil and (v or v2) then
		self.props.onDragEnd()
	elseif self.props.onDragStartLower ~= nil and not p.lowerKnobIsSelected and self.state.lowerKnobIsSelected then
		self.props.onDragStartLower()
	elseif self.props.onDragStartUpper ~= nil and not p.upperKnobIsSelected and self.state.upperKnobIsSelected then
		self.props.onDragStartUpper()
	end
end

function GenericSlider:willUnmount()
	self:stopListeningForDrag()
end

function GenericSlider:onInputBegan(input, flag)
	if self.props.disabled then
		return
	end

	if input.UserInputState ~= Enum.UserInputState.Begin then
		return
	end

	local userInputType = input.UserInputType

	if userInputType ~= Enum.UserInputType.MouseButton1 and userInputType ~= Enum.UserInputType.Touch then
		return
	end

	if userInputType == Enum.UserInputType.Touch and not flag then
		return
	end

	local x = input.Position.X
	self:processDrag(x)
	self:startListeningForDrag()
end

function GenericSlider:startListeningForDrag()
	local current = self.rootRef.current

	if current == nil then
		return
	end

	if self.dragging then
		return
	end

	if self.canUseUserInputService then
		local function onInputChanged(input)
			if not self.dragging then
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
		end

		if self.props.containerRef then
			self.moveConnection = self.props.containerRef.current.InputChanged:Connect(onInputChanged)
		else
			self.moveConnection = UserInputService.InputChanged:Connect(onInputChanged)
		end

		self.releaseConnection = UserInputService.InputEnded:Connect(function(input)
			local userInputType = input.UserInputType
			if userInputType ~= Enum.UserInputType.MouseButton1 and userInputType ~= Enum.UserInputType.Touch then
				return
			end

			self:stopListeningForDrag()

			if not self.props.containerRef then
				self:processOneKnobDrag(input.Position.X)
			end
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
			self:processOneKnobDrag(x)
		end)

		self.focusLostConnection = sliderPluginGuiInputCapturer.MouseLeave:Connect(function(x)
			self:stopListeningForDrag()
			self:processOneKnobDrag(x)
		end)

		sliderPluginGuiInputCapturer.Parent = pluginGui
		self.inputCapturerButton = sliderPluginGuiInputCapturer
	end

	self.dragging = true

	if self.lowerKnobDrag and self.props.onDragStartLower ~= nil then
		self.props.onDragStartLower()
	end

	if self.upperKnobDrag and self.props.onDragStartUpper ~= nil then
		self.props.onDragStartUpper()
	end
end

function GenericSlider:getSteppedValue(x)
	local current = self.rootRef.current
	if current == nil then
		return 0
	end

	local min = self.props.min
	local max = self.props.max
	local stepInterval = self.props.stepInterval

	local x2 = current.AbsoluteSize.X
	local value = x - current.AbsolutePosition.X
	local clamped = math.clamp(value, 0, x2)
	local sum = clamped / x2 * (max - min) + min
	return math.floor(sum / stepInterval + 0.5) * stepInterval
end

function GenericSlider:processDrag(x)
	if self:hasTwoKnobs() then
		self:processTwoKnobDrag(x)
	else
		self:processOneKnobDrag(x)
	end
end

function GenericSlider:processOneKnobDrag(x)
	if self:hasTwoKnobs() then
		return
	end

	local steppedValue = self:getSteppedValue(x)
	self.lowerKnobDrag = true

	if steppedValue ~= self.props.lowerValue then
		self.props.onValueChanged(steppedValue)
	end
end

function GenericSlider:processTwoKnobDrag(x)
	local steppedValue = self:getSteppedValue(x)
	local maxSteppedValue = self.props.lowerValue
	local minSteppedValue = self.props.upperValue

	if not self.lowerKnobDrag and not self.upperKnobDrag then
		if steppedValue == maxSteppedValue then
			self.lowerKnobDrag = true
		end
		if steppedValue == minSteppedValue then
			self.upperKnobDrag = true
		end
	elseif self.lowerKnobDrag and self.upperKnobDrag then
		if minSteppedValue <= steppedValue - self.props.stepInterval then
			self.upperKnobDrag = true
			self.lowerKnobDrag = false
			minSteppedValue = steppedValue
		elseif maxSteppedValue >= steppedValue + self.props.stepInterval then
			self.upperKnobDrag = false
			self.lowerKnobDrag = true
			maxSteppedValue = steppedValue
		end
	elseif self.lowerKnobDrag then
		if minSteppedValue >= steppedValue then
			maxSteppedValue = steppedValue
		end
	elseif self.upperKnobDrag and maxSteppedValue <= steppedValue then
		minSteppedValue = steppedValue
	end

	if minSteppedValue ~= self.props.upperValue or maxSteppedValue ~= self.props.lowerValue then
		self.props.onValueChanged(maxSteppedValue, minSteppedValue)
	end
end

function GenericSlider:stopListeningForDrag()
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

	self.dragging = false
	self.lowerKnobDrag = false
	self.upperKnobDrag = false

	if self.props.onDragEnd ~= nil then
		self.props.onDragEnd()
	end
end

function GenericSlider:hasTwoKnobs(): boolean
	return self.props.upperValue ~= nil
end

return Roact.forwardRef(function(p, imageButtonRef)
	local selectedCursor = useCursorByType(CursorType.SelectedKnob)
	local unselectedCursor = useCursorByType(CursorType.UnselectedKnob)
	p = Cryo.Dictionary.join(p, {
		selectedCursor = selectedCursor,
		unselectedCursor = unselectedCursor,
	})

	return Roact.createElement(
		GenericSlider,
		Cryo.Dictionary.join(p, { imageButtonRef = imageButtonRef })
	)
end)