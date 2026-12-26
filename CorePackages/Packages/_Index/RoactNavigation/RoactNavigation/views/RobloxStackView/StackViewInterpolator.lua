-- 10 of 10 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local RobloxStackView = script.Parent
local root = RobloxStackView.Parent.Parent

local getSceneIndicesForInterpolationInputRange = require(root.utils.getSceneIndicesForInterpolationInputRange)
local lerp = require(root.utils.lerp)

local function forInitial(props)
	local initialPositionValue = props.initialPositionValue
	local scene = props.scene

	local forceHidden = initialPositionValue ~= scene.index
	local translate = if forceHidden then 1_000_000 else 0
	return {
		forceHidden = forceHidden,
		initialPosition = UDim2.new(0, translate, 0, translate),
		positionStep = nil,
	}
end

local function forHorizontal(props)
	local initialPositionValue = props.initialPositionValue
	local layout = props.layout
	local scene = props.scene

	if not layout.isMeasured then
		return forInitial(props)
	end

	local interpolate = getSceneIndicesForInterpolationInputRange(props)

	if not interpolate then
		return {
			forceHidden = true,
			initialPosition = UDim2.new(0, 100_000, 0, 100_000),
			positionStep = nil,
		}
	end

	local first = interpolate.first
	local last = interpolate.last
	local index = scene.index

	local width = layout.initWidth

	local function calculate(positionValue) -- 2 equivalent calls inferred from this helper
		if positionValue < first then
			return width
		elseif positionValue < index then
			return lerp(width, 0, (positionValue - first) / (index - first))
		elseif positionValue == index then
			return 0
		elseif positionValue < last then
			return lerp(0, -width, (positionValue - index) / (last - index))
		end
		return -width
	end

	local function stepper(cardRef, positionValue)
		local cardInstance = cardRef.current
		if not cardInstance then
			return
		end

		local oldPosition = cardInstance.Position
		cardInstance.Position = UDim2.new(
			oldPosition.X.Scale,
			calculate(positionValue), -- inferred equivalent call
			oldPosition.Y.Scale,
			oldPosition.Y.Offset
		)
	end

	local initialPosition = UDim2.new(0, calculate(initialPositionValue), 0, 0) -- inferred equivalent call

	return {
		initialPosition = initialPosition,
		positionStep = stepper,
	}
end

local function forVertical(props)
	local initialPositionValue = props.initialPositionValue
	local layout = props.layout
	local scene = props.scene

	if not layout.isMeasured then
		return forInitial(props)
	end

	local interpolate = getSceneIndicesForInterpolationInputRange(props)

	if not interpolate then
		return {
			forceHidden = true,
			initialPosition = UDim2.new(0, 100_000, 0, 100_000),
			positionStep = nil,
		}
	end

	local first = interpolate.first
	local index = scene.index
	local height = layout.initHeight

	local function calculate(positionValue)
		if positionValue < first then
			return height
		elseif positionValue < index then
			return lerp(height, 0, (positionValue - first) / (index - first))
		end
		return 0
	end

	local function stepper(cardRef, positionValue)
		local cardInstance = cardRef.current
		if not cardInstance then
			return
		end

		local oldPosition = cardInstance.Position
		cardInstance.Position = UDim2.new(
			oldPosition.X.Scale,
			oldPosition.X.Offset,
			oldPosition.Y.Scale,
			calculate(positionValue)
		)
	end

	local initialPosition = UDim2.new(0, 0, 0, calculate(initialPositionValue))

	return {
		initialPosition = initialPosition,
		positionStep = stepper,
	}
end

local function forFade(props)
	local initialPositionValue = props.initialPositionValue
	local layout = props.layout
	local scene = props.scene

	if not layout.isMeasured then
		return forInitial(props)
	end

	local interpolate = getSceneIndicesForInterpolationInputRange(props)

	if not interpolate then
		return {
			forceHidden = true,
			initialPosition = UDim2.new(0, 100_000, 0, 100_000),
			positionStep = nil,
		}
	end

	local index = scene.index

	local function calculate(positionValue): boolean -- 2 equivalent calls inferred from this helper
		return positionValue >= index - 0.5
	end

	local function stepper(cardRef, positionValue)
		local cardInstance = cardRef.current
		if not cardInstance then
			return
		end

		cardInstance.Visible = calculate(positionValue) -- inferred equivalent call
	end

	return {
		forceHidden = not calculate(initialPositionValue), -- inferred equivalent call
		initialPosition = UDim2.new(0, 0, 0, 0),
		positionStep = stepper,
	}
end

return {
	forHorizontal = forHorizontal,
	forVertical = forVertical,
	forFade = forFade,
}