local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local Otter = require(parent4.Otter)

local Colors = require(parent2.Style.Colors)
local GenericSlider = require(parent3.Core.Slider.GenericSlider)
local Images = require(parent2.ImageSet.Images)

local v = { frequency = 5 }

local divideTransparency = require(parent3.Utility.divideTransparency)
local lerp = require(parent3.Utility.lerp)

local function makeAppSlider(kind: string, flag)
	local appSlider = Roact.PureComponent:extend("AppSliderFor" .. kind)

	appSlider.defaultProps = {
		textInputEnabled = false,
		stepInterval = 1,
		width = UDim.new(1, 0),
		customPressedKnobShadowTransparencyLower = 1,
	}

	function appSlider:init()
		local v2
		self.pressedProgressLower, v2 = Roact.createBinding(0)
		local v3
		self.pressedProgressUpper, v3 = Roact.createBinding(0)
		self.disabled, self.setDisabled = Roact.createBinding(self.props.isDisabled)
		self.style, self.setStyle = Roact.createBinding(self.props.style)

		self.wasUnmounted = false

		local joinedBindings = Roact.joinBindings({
			disabled = self.disabled,
			pressedProgressLower = self.pressedProgressLower,
			pressedProgressUpper = self.pressedProgressUpper,
			style = self.style,
		})

		self.trackColor = joinedBindings:map(function(value)
			return value.style.Theme.UIMuted.Color
		end)

		self.trackTransparency = joinedBindings:map(function(value)
			return divideTransparency(value.style.Theme.UIMuted.Transparency, if value.disabled then 2 else 1)
		end)

		self.trackFillColor = joinedBindings:map(function(value)
			return value.style.Theme[kind].Color
		end)

		self.trackFillTransparency = joinedBindings:map(function(value)
			return divideTransparency(value.style.Theme[kind].Transparency, if value.disabled then 2 else 1)
		end)

		self.knobColorLower = joinedBindings:map(function(data)
			if data.disabled then
				return Colors.Pumice
			end

			local white = Color3.new(1, 1, 1)

			local v = Colors.Pumice
			if kind ~= "SystemPrimaryDefault" then
				v = data.style.Theme[kind].Color
			end

			return white:lerp(v, data.pressedProgressLower)
		end)

		self.knobColorUpper = joinedBindings:map(function(data)
			if data.disabled then
				return Colors.Pumice
			end

			local white = Color3.new(1, 1, 1)

			local v = Colors.Pumice
			if kind ~= "SystemPrimaryDefault" then
				v = data.style.Theme[kind].Color
			end

			return white:lerp(v, data.pressedProgressUpper)
		end)

		self.knobTransparency = joinedBindings:map(function(value)
			return divideTransparency(value.style.Theme[kind].Transparency, if value.disabled then 2 else 1)
		end)

		self.knobShadowTransparencyLower = joinedBindings:map(function(data)
			if data.disabled then
				return 1
			end
			local customPressedKnobShadowTransparencyLower = self.props.customPressedKnobShadowTransparencyLower
			return lerp(
				data.style.Theme.DropShadow.Transparency,
				customPressedKnobShadowTransparencyLower,
				data.pressedProgressLower
			)
		end)

		self.knobShadowTransparencyUpper = joinedBindings:map(function(data)
			if data.disabled then
				return 1
			end
			return lerp(data.style.Theme.DropShadow.Transparency, 1, data.pressedProgressUpper)
		end)

		self.pressedMotorLower = Otter.createSingleMotor(0)
		self.pressedMotorLower:onStep(v2)

		self.pressedMotorUpper = Otter.createSingleMotor(0)
		self.pressedMotorUpper:onStep(v3)

		function self.onDragStartLower()
			if self.props.onDragStartLower then
				self.props.onDragStartLower()
			end

			if not self.wasUnmounted then
				self.pressedMotorLower:setGoal(Otter.spring(1, v))
			end
		end

		function self.onDragStartUpper()
			if self.props.onDragStartUpper then
				self.props.onDragStartUpper()
			end

			if not self.wasUnmounted then
				self.pressedMotorUpper:setGoal(Otter.spring(1, v))
			end
		end

		function self.onDragEnd()
			if self.props.onDragEnd then
				self.props.onDragEnd()
			end

			if not self.wasUnmounted then
				self.pressedMotorLower:setGoal(Otter.spring(0, v))
				self.pressedMotorUpper:setGoal(Otter.spring(0, v))
			end
		end
	end

	function appSlider:render()
		local props = self.props

		local customKnobColorLower = props.customKnobColorLower or self.knobColorLower

		local props2 = {
			min = props.min,
			max = props.max,
			stepInterval = props.stepInterval,
			isDisabled = props.isDisabled,
			width = props.width,
			position = props.position,
			anchorPoint = props.anchorPoint,
			layoutOrder = props.layoutOrder,

			onValueChanged = props.onValueChanged,
			onDragStartLower = self.onDragStartLower,
			onDragStartUpper = self.onDragStartUpper,
			onDragEnd = self.onDragEnd,

			trackImage = Images["component_assets/circle_16"],
			trackColor = self.trackColor,
			trackTransparency = self.trackTransparency,
			trackSliceCenter = Rect.new(8, 8, 8, 8),

			trackFillImage = Images["component_assets/circle_16"],
			trackFillColor = self.trackFillColor,
			trackFillTransparency = self.trackFillTransparency,
			trackFillSliceCenter = Rect.new(8, 8, 8, 8),

			knobImage = Images["component_assets/circle_28_padding_10"],
			knobColorLower = customKnobColorLower,
			knobColorUpper = self.knobColorUpper,
			knobTransparency = self.knobTransparency,

			knobImagePadding = 10,

			knobShadowImage = Images["component_assets/dropshadow_28"],
			knobShadowTransparencyLower = self.knobShadowTransparencyLower,
			knobShadowTransparencyUpper = self.knobShadowTransparencyUpper,

			[Roact.Ref] = props.forwardedRef,
			NextSelectionUp = props.NextSelectionUp,
			NextSelectionDown = props.NextSelectionDown,
			focusController = props.focusController,
			customTrack = props.customTrack,
			customKnobHeight = props.customKnobHeight,
			customKnobBorderSize = props.customKnobBorderSize,
			customKnobBorderColor = props.customKnobBorderColor,

			containerRef = props.containerRef,
		}

		if flag then
			props2.upperValue = props.upperValue
			props2.lowerValue = props.lowerValue
		else
			props2.lowerValue = props.value
		end

		return Roact.createElement(GenericSlider, props2)
	end

	function appSlider:didMount()
		self.pressedMotorLower:start()
		self.pressedMotorUpper:start()
	end

	function appSlider:didUpdate(p)
		if p.style ~= self.props.style then
			self.setStyle(self.props.style)
		end

		if p.isDisabled ~= self.props.isDisabled then
			self.setDisabled(self.props.isDisabled)

			if self.props.isDisabled then
				self.pressedMotorLower:setGoal(Otter.spring(0, v))
				self.pressedMotorUpper:setGoal(Otter.spring(0, v))
			end
		end
	end

	function appSlider:willUnmount()
		self.wasUnmounted = true

		self.pressedMotorLower:destroy()
		self.pressedMotorUpper:destroy()
	end

	return appSlider
end

return makeAppSlider