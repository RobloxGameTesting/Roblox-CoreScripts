local Constants = require(script.Parent.Constants)
local Types = require(script.Parent.Types)

local CameraMath = {}

function CameraMath.getPartsBounds(items)
	local v
	local v2
	for _, item in items do
		local cframe = item.CFrame
		local halfSize = item.Size / 2
		local sum = (cframe.XVector * halfSize.X):Abs()
			+ (cframe.YVector * halfSize.Y):Abs()
			+ (cframe.ZVector * halfSize.Z):Abs()
		local difference = cframe.Position - sum
		local position = cframe.Position + sum
		v = if v then v:Min(difference) else difference
		v2 = if v2 then v2:Max(position) else position
	end

	if not v or not v2 then
		return nil
	end
	return {
		cframe = CFrame.new((v + v2) / 2),
		size = v2 - v,
	}
end

function CameraMath.getBoundsRadius(vector3: Vector3, padding: number): number
	return (vector3 / 2).Magnitude * padding
end

function CameraMath.getFitDistance(radius: number, degrees: number, p: number): number
	local angle = math.rad(degrees) / 2
	local v = math.atan(math.tan(angle) * p)
	return radius / math.sin(math.min(angle, v))
end

function CameraMath.wrapDeg(x: number)
	local deg = x % 360
	if deg > 180 then
		deg -= 360
	end
	return deg
end

function CameraMath.clampYawDeg(value: number, p)
	if p then
		return math.clamp(value, p.min, p.max)
	end
	return CameraMath.wrapDeg(value)
end

function CameraMath.clampPitchDeg(value: number, p): number
	local pitchHardLimitDeg = Constants.PitchHardLimitDeg
	local value2 = if p then math.clamp(value, p.min, p.max) else value
	return math.clamp(value2, -pitchHardLimitDeg, pitchHardLimitDeg)
end

function CameraMath.clampPan(vector2: Vector2, p: number, p2: number): Vector2
	local maxDistance = p * p2
	if vector2.Magnitude <= maxDistance then
		return vector2
	end
	if maxDistance <= 0 then
		return Vector2.zero
	end
	return vector2.Unit * maxDistance
end

function CameraMath.applyZoomSteps(p: number, p2: number)
	return p * Constants.ZoomBasePerStep ^ (-p2)
end

function CameraMath.getStudsPerPixel(p, degrees: number, p2: number, p3: number)
	local product = CameraMath.getFitDistance(p.radius, degrees, p2) * p.zoomScale
	return 2 * product * math.tan(math.rad(degrees) / 2) / p3
end

function CameraMath.getCameraCFrame(data, fieldOfViewDeg: number, aspectRatio: number): CFrame
	local z = CameraMath.getFitDistance(data.radius, fieldOfViewDeg, aspectRatio) * data.zoomScale
	return CFrame.new(data.target)
		* CFrame.Angles(0, math.rad(data.yawDeg) + math.pi, 0)
		* CFrame.Angles(math.rad(-data.pitchDeg), 0, 0)
		* CFrame.new(data.pan.X, data.pan.Y, z)
end

function CameraMath.lerpState(data, data2, alpha: number, flag: boolean)
	local yawDegDifference = data2.yawDeg - data.yawDeg
	if flag then
		yawDegDifference = CameraMath.wrapDeg(yawDegDifference)
	end
	local sum = data.yawDeg + yawDegDifference * alpha
	return {
		target = data.target:Lerp(data2.target, alpha),
		radius = data.radius + (data2.radius - data.radius) * alpha,
		yawDeg = if flag then CameraMath.wrapDeg(sum) else sum,
		pitchDeg = data.pitchDeg + (data2.pitchDeg - data.pitchDeg) * alpha,
		zoomScale = data.zoomScale + (data2.zoomScale - data.zoomScale) * alpha,
		pan = data.pan:Lerp(data2.pan, alpha),
	}
end

function CameraMath.fitCameraToBounds(cframe: CFrame, vector3: Vector3, data)
	local fieldOfViewDeg = data and data.fieldOfViewDeg or Constants.DefaultFieldOfViewDeg
	local aspectRatio = data and data.aspectRatio or 1
	local padding = data and data.padding or Constants.DefaultPadding
	local data2 = {
		target = cframe.Position,
		radius = CameraMath.getBoundsRadius(vector3, padding),
		yawDeg = data and data.yawDeg or 0,
		pitchDeg = data and data.pitchDeg or 0,
		zoomScale = 1,
		pan = Vector2.zero,
	}
	local fitDistance = CameraMath.getFitDistance(data2.radius, fieldOfViewDeg, aspectRatio)
	return CameraMath.getCameraCFrame(data2, fieldOfViewDeg, aspectRatio), fitDistance
end

return CameraMath