local AvatarViewport = script:FindFirstAncestor("AvatarViewport")
local Constants = require(AvatarViewport.Constants)

local GetFIntAvatarViewportGamepadYawDegreesPerSecond = require(AvatarViewport.Flags.GetFIntAvatarViewportGamepadYawDegreesPerSecond)

local GetFIntAvatarViewportGamepadZoomGestureSpeedPerSecond = require(AvatarViewport.Flags.GetFIntAvatarViewportGamepadZoomGestureSpeedPerSecond)

local function getThumbstickAxis(vector2: Vector2, p: number): number -- 2 equivalent calls inferred from this helper
	local magnitude = vector2.Magnitude
	if magnitude < p then
		return 0
	end

	local angle = math.atan2(vector2.Y, vector2.X)
	local v = math.abs(math.cos(angle) * p)
	return math.max(math.abs(vector2.X) - v, 0) / (1 - v) * math.sign(vector2.X)
end

local function getThumbstickAxisY(vector2: Vector2, p: number): number -- 1 equivalent call inferred from this helper
	local magnitude = vector2.Magnitude
	if magnitude < p then
		return 0
	end

	local angle = math.atan2(vector2.Y, vector2.X)
	local v = math.abs(math.sin(angle) * p)
	return math.max(math.abs(vector2.Y) - v, 0) / (1 - v) * math.sign(vector2.Y)
end

local function computeYawDeltaDegrees(vector2: Vector2, p: number, p2: number, p3: number)
	local thumbstickAxis = getThumbstickAxis(vector2, p3) -- inferred equivalent call
	if thumbstickAxis == 0 then
		return 0
	end

	return -thumbstickAxis * p2 * p
end

local function isRotating(vector2: Vector2, p: number): boolean
	return getThumbstickAxis(vector2, p) ~= 0 -- inferred equivalent call
end

local function computeZoomGestureDelta(vector2: Vector2, p: number, p2: number, p3: number, p4: number)
	local thumbstickAxisY = getThumbstickAxisY(vector2, p3) -- inferred equivalent call
	if math.abs(thumbstickAxisY) < p4 then
		return 0
	end

	return thumbstickAxisY * p2 * p
end

return {
	getThumbstickAxis = getThumbstickAxis,
	getThumbstickAxisY = getThumbstickAxisY,
	computeYawDeltaDegrees = computeYawDeltaDegrees,
	computeZoomGestureDelta = computeZoomGestureDelta,
	isRotating = isRotating,
	defaultDeadzone = Constants.GamepadThumbstickDeadzone,
	getDefaultYawSpeedDegPerSecond = GetFIntAvatarViewportGamepadYawDegreesPerSecond,
	getDefaultZoomGestureSpeedPerSecond = GetFIntAvatarViewportGamepadZoomGestureSpeedPerSecond,
	defaultZoomAxisThreshold = Constants.GamepadZoomAxisThreshold,
}