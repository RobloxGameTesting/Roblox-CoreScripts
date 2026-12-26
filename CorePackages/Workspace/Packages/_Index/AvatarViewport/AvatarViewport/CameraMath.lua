local Constants = require(script.Parent.Constants)

local CameraMath = {}

function CameraMath.clampYRotDeg(value: number): number
	return math.clamp(value, -Constants.YRotMaxDeg, Constants.YRotMaxDeg)
end

function CameraMath.clampDistanceScale(cameraDistanceScale: number): number
	return math.clamp(cameraDistanceScale, Constants.ZoomMinScale, Constants.ZoomMaxScale)
end

function CameraMath.getSliderValueFromYRotDeg(x: number): number
	return math.clamp(
		x * Constants.SliderMax / Constants.YRotMaxDeg,
		-Constants.SliderMax,
		Constants.SliderMax
	)
end

function CameraMath.getYRotDegFromSliderValue(value: number): number
	return math.clamp(
		value * Constants.YRotMaxDeg / Constants.SliderMax,
		-Constants.YRotMaxDeg,
		Constants.YRotMaxDeg
	)
end

function CameraMath.getCameraDistanceScaleFromSliderValue(value: number)
	local v = -value / Constants.SliderMax + 1
	return (1 - Constants.ZoomMinScale) * v * v + Constants.ZoomMinScale
end

function CameraMath.getSliderValueFromCameraDistanceScale(x: number): number
	local ratio = (x - Constants.ZoomMinScale) / (1 - Constants.ZoomMinScale)
	local v = math.sqrt(math.max(0, ratio))
	return math.clamp((v - 1) * -Constants.SliderMax, -Constants.SliderMax, Constants.SliderMax)
end

function CameraMath.adjustDistanceScaleByZoomGesture(p: number, p2: number)
	local sliderValue = CameraMath.getSliderValueFromCameraDistanceScale(p)

	sliderValue = math.clamp(sliderValue + p2 * 2, -Constants.SliderMax, Constants.SliderMax)
	return CameraMath.clampDistanceScale(CameraMath.getCameraDistanceScaleFromSliderValue(sliderValue))
end

function CameraMath.adjustDistanceScaleBySliderStep(p: number, p2: number)
	local sliderValue = CameraMath.getSliderValueFromCameraDistanceScale(p)
	sliderValue = math.clamp(sliderValue + p2, -Constants.SliderMax, Constants.SliderMax)
	return CameraMath.clampDistanceScale(CameraMath.getCameraDistanceScaleFromSliderValue(sliderValue))
end

CameraMath.PINCH_DELTA_TO_ZOOM_DELTA = 0.05

return CameraMath