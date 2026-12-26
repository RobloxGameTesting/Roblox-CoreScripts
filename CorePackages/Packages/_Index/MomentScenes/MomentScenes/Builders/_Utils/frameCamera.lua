local avatarFloorPosition = require(script.Parent.avatarFloorPosition)

local MomentScenes = script:FindFirstAncestor("MomentScenes")
local parent = MomentScenes.Parent
local SafeFlags = require(parent.SafeFlags)

local getFString = SafeFlags.createGetFString("MomentScenesFrameCameraPadding", "2")

local function cameraPadding(): number? -- 1 equivalent call inferred from this helper
	local fString = tonumber(getFString())
	if fString == nil or fString <= 0 then
		return 2
	end
	return fString
end

local function headTopAboveRoot(humanoidRootPart, head) -- 2 equivalent calls inferred from this helper
	return head.Position.Y - humanoidRootPart.Position.Y + 0.5 * head.Size.Y
end

local function emptyFit()
	return CFrame.lookAt(Vector3.new(0, 2.5, 8), Vector3.new(0, 2, 0)), Vector3.new(0, 2, 0), 8
end

local function distanceToFit(vector: Vector3, degrees: number)
	local angle = math.rad(degrees) / 2
	local angle2 = math.atan(math.tan(angle) * 0.5625)
	local v = if math.tan(angle) > 0 then vector.Y / 2 / math.tan(angle) else 8
	local v2 = if math.tan(angle2) > 0 then vector.X / 2 / math.tan(angle2) else 8
	return math.max(v, v2, 1) * cameraPadding() -- inferred equivalent call
end

local function fitBox(vector3: Vector3, vector3_2: Vector3, degrees: number)
	local vector = vector3_2 - vector3
	local target = (vector3 + vector3_2) / 2
	local z = distanceToFit(vector, degrees)
	return CFrame.lookAt(target + Vector3.new(0, 0, z), target), target, z
end

local function fitStandingCharacters(instances, degrees: number)
	local vector3 = Vector3.new(math.huge, math.huge, math.huge)
	local vector3_2 = Vector3.new(-math.huge, -math.huge, -math.huge)
	local flag = false
	for _, instance in instances do
		local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
		local head = instance:FindFirstChild("Head")
		local heightForCharacter = avatarFloorPosition.heightForCharacter(instance)
		if
			humanoidRootPart ~= nil
			and humanoidRootPart:IsA("BasePart")
			and head ~= nil
			and head:IsA("BasePart")
			and heightForCharacter ~= nil
		then
			flag = true
			local sum = heightForCharacter + headTopAboveRoot(humanoidRootPart, head) -- inferred equivalent call
			local v = sum * 0.24
			local position = humanoidRootPart.Position
			vector3 = Vector3.new(
				math.min(vector3.X, position.X - v),
				math.min(vector3.Y, 0),
				math.min(vector3.Z, position.Z - 0.75)
			)

			vector3_2 = Vector3.new(
				math.max(vector3_2.X, position.X + v),
				math.max(vector3_2.Y, sum),
				math.max(vector3_2.Z, position.Z + 0.75)
			)
		end
	end

	if not flag then
		return emptyFit()
	end
	return fitBox(vector3, vector3_2, degrees)
end

local function fitStandingFace(instances, degrees: number)
	local vector3 = Vector3.new(math.huge, math.huge, math.huge)
	local vector3_2 = Vector3.new(-math.huge, -math.huge, -math.huge)
	local flag = false
	for _, instance in instances do
		local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
		local head = instance:FindFirstChild("Head")
		local heightForCharacter = avatarFloorPosition.heightForCharacter(instance)
		if
			humanoidRootPart ~= nil
			and humanoidRootPart:IsA("BasePart")
			and head ~= nil
			and head:IsA("BasePart")
			and heightForCharacter ~= nil
		then
			flag = true
			local sum = heightForCharacter + headTopAboveRoot(humanoidRootPart, head) -- inferred equivalent call
			local position = humanoidRootPart.Position
			vector3 = Vector3.new(
				math.min(vector3.X, position.X - 0.7),
				math.min(vector3.Y, sum - 2),
				math.min(vector3.Z, position.Z - 0.5)
			)

			vector3_2 = Vector3.new(
				math.max(vector3_2.X, position.X + 0.7),
				math.max(vector3_2.Y, sum),
				math.max(vector3_2.Z, position.Z + 0.5)
			)
		end
	end

	if not flag then
		return emptyFit()
	end
	return fitBox(vector3, vector3_2, degrees)
end

return {
	fitStandingCharacters = fitStandingCharacters,
	fitStandingFace = fitStandingFace,
}