local Foundation = script:FindFirstAncestor("Foundation")

local DragIntent = require(Foundation.Enums.DragIntent)
local InternalDrawerSide = require(Foundation.Enums.InternalDrawerSide)

local function openSign(p): number -- 1 equivalent call inferred from this helper
	return if p == InternalDrawerSide.Start then 1 else -1
end

local function closeSign(p)
	return -openSign(p) -- inferred equivalent call
end

local function distanceAlong(p: number, startX: number, lastX: number): number -- 1 equivalent call inferred from this helper
	return math.max(0, (lastX - startX) * p)
end

local function velocityAlong(a: number, b: number): number -- 1 equivalent call inferred from this helper
	return b * a
end

local function classifyDrag(value: number, value2: number, p: number, p2: number?)
	local v = math.abs(value)
	local v2 = math.abs(value2)
	if v2 > p and v <= v2 then
		return DragIntent.Ignore
	end
	if v <= p then
		return DragIntent.Pending
	end
	if p2 ~= nil and value * p2 <= 0 then
		return DragIntent.Ignore
	end
	return DragIntent.Claim
end

local function freshVelocity(velocityX: number, lastTime: number, p: number): number -- 1 equivalent call inferred from this helper
	if p - lastTime > 0.1 then
		return 0
	end
	return velocityX
end

local function progress(p: number, p2: number): number
	if p2 <= 0 then
		return 0
	end
	return math.clamp(p / p2, 0, 1)
end

local function passedThreshold(p: number, p2: number, p3: number, p4: number, p5: number): boolean -- 1 equivalent call inferred from this helper
	if p2 <= 0 then
		return false
	end
	if p3 >= p5 then
		return true
	end
	return p > 0 and p >= p4 * p2
end

local function resolveThreshold(p: number?, p2: number): number? -- 2 equivalent calls inferred from this helper
	if p == nil then
		return p2
	end
	return p
end

local function resolveThresholds(p)
	return resolveThreshold(p.distanceFraction, 0.3), resolveThreshold(p.velocityThreshold, 400) -- inferred equivalent call
end

local function shouldCommit(data, p: number, p2: number, p3: number, p4: number, p5: number)
	local distanceAlong2 = distanceAlong(p, data.startX, data.lastX) -- inferred equivalent call
	local freshVelocity2 = freshVelocity(data.velocityX, data.lastTime, p5) -- inferred equivalent call
	return passedThreshold(distanceAlong2, p2, velocityAlong(p, freshVelocity2), p3, p4) -- inferred equivalent call
end

return {
	DEFAULT_DISTANCE_FRACTION = 0.3,
	DEFAULT_VELOCITY_THRESHOLD = 400,
	classifyDrag = classifyDrag,
	closeSign = closeSign,
	distanceAlong = distanceAlong,
	freshVelocity = freshVelocity,
	openSign = openSign,
	passedThreshold = passedThreshold,
	progress = progress,
	resolveThresholds = resolveThresholds,
	shouldCommit = shouldCommit,
	velocityAlong = velocityAlong,
}