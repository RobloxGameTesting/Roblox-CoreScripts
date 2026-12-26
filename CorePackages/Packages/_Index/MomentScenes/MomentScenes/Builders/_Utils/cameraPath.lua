local function wrap01(x: number): number -- 1 equivalent call inferred from this helper
	if x < 0 then
		return 0
	end
	if x > 1 then
		return x - math.floor(x)
	end
	return x
end

local function catmull(degrees: number, degrees2: number, degrees3: number, degrees4: number, p: number): number -- 2 equivalent calls inferred from this helper
	local product = p * p
	local product2 = product * p
	return (
		degrees2 * 2
		+ (-degrees + degrees3) * p
		+ (degrees * 2 - degrees2 * 5 + degrees3 * 4 - degrees4) * product
		+ (-degrees + degrees2 * 3 - degrees3 * 3 + degrees4) * product2
	)
		* 0.5
end

local function wrappedKey(list, p: number) -- 2 equivalent calls inferred from this helper
	local len = #list
	return list[(p - 1) % len + 1]
end

local function sampleSegment(list, key: number, key2: number, p: number)
	local len = #list
	local v = if len >= 3 then wrappedKey(list, key - 1) else list[key] -- inferred equivalent call
	local item = list[key]
	local item2 = list[key2]
	local v2 = if len >= 3 then wrappedKey(list, key2 + 1) else list[key2] -- inferred equivalent call
	return
		catmull(v.yawDegrees, item.yawDegrees, item2.yawDegrees, v2.yawDegrees, p), -- inferred equivalent call
		catmull(v.pitchDegrees, item.pitchDegrees, item2.pitchDegrees, v2.pitchDegrees, p) -- inferred equivalent call
end

local function sampleKeys(list, p: number)
	if #list == 0 then
		return 0, 0
	end
	if #list == 1 then
		return list[1].yawDegrees, list[1].pitchDegrees
	end
	local wrap01_2 = wrap01(p) -- inferred equivalent call
	local item = list[1]
	local item2 = list[#list]
	if wrap01_2 <= item.alpha then
		return item.yawDegrees, item.pitchDegrees
	end
	if wrap01_2 >= item2.alpha then
		local remaining = 1 - item2.alpha
		if remaining <= 0 then
			return item2.yawDegrees, item2.pitchDegrees
		end
		return sampleSegment(list, #list, 1, (wrap01_2 - item2.alpha) / remaining)
	end
	for i = 1, #list - 1 do
		local item3 = list[i]
		local item4 = list[i + 1]
		if wrap01_2 <= item4.alpha then
			local alphaDifference = item4.alpha - item3.alpha
			local v = if alphaDifference > 0 then (wrap01_2 - item3.alpha) / alphaDifference else 0
			return sampleSegment(list, i, i + 1, v)
		end
	end
	return item2.yawDegrees, item2.pitchDegrees
end

local function cframeAroundLookAt(target: Vector3, z: number, degrees: number, degrees2: number): CFrame
	local worldVector = (
		CFrame.Angles(0, math.rad(degrees), 0)
		* CFrame.Angles(-math.rad(degrees2), 0, 0)
	):VectorToWorldSpace(
		Vector3.new(0, 0, z)
	)
	return CFrame.lookAt(target + worldVector, target)
end

local function eval(target: Vector3, z: number, list, p: number)
	local keys, degrees = sampleKeys(list, p)
	return cframeAroundLookAt(target, z, keys, degrees)
end

local function cframeAroundCamera(cframe: CFrame, p: number, degrees: number, degrees2: number): CFrame
	local position = cframe.Position + cframe.LookVector * p
	local cframe2 = CFrame.fromAxisAngle(Vector3.yAxis, math.rad(degrees))

	local worldVector = cframe2:VectorToWorldSpace(cframe.RightVector)
	local cframe3 = CFrame.fromAxisAngle(worldVector, -math.rad(degrees2)) * cframe2
	return CFrame.new(position) * cframe3 * CFrame.new(-position) * cframe
end

local function evalAroundCamera(cframe: CFrame, p: number, list, p2: number)
	local keys, degrees = sampleKeys(list, p2)
	return cframeAroundCamera(cframe, p, keys, degrees)
end

local list = {
	{ alpha = 0, yawDegrees = 0, pitchDegrees = 0 },
	{ alpha = 0.35, yawDegrees = 8, pitchDegrees = 4 },
	{ alpha = 0.7, yawDegrees = -6, pitchDegrees = 2 },
	{ alpha = 1, yawDegrees = 0, pitchDegrees = 0 },
}

local fullOrbit = {
	{ alpha = 0, yawDegrees = 0, pitchDegrees = 12 },
	{ alpha = 1, yawDegrees = 360, pitchDegrees = 12 },
}

local static = {
	{ alpha = 0, yawDegrees = 0, pitchDegrees = 0 },
}

local byKind = {
	static = static,
	subtle = list,
	closeup = list,
	fullOrbit = fullOrbit,
}

local function resolve(kind: string?)
	if kind == "static" or kind == "subtle" or kind == "closeup" or kind == "fullOrbit" then
		return byKind[kind]
	end

	return list
end

local function framingFor(kind: string?): string
	if kind == "closeup" then
		return "face"
	end
	return "standing"
end

return {
	eval = eval,
	evalAroundCamera = evalAroundCamera,
	cframeAroundLookAt = cframeAroundLookAt,
	cframeAroundCamera = cframeAroundCamera,
	sampleKeys = sampleKeys,
	resolve = resolve,
	framingFor = framingFor,
	EMOTE_ORBIT = list,
	FULL_ORBIT = fullOrbit,
	STATIC = static,
}