local CharacterUtility = {}

local function getHeadAttachments(instance)
	local nameSet = {}
	local head = instance:FindFirstChild("Head")
	if head then
		for _, attachment in pairs(head:GetChildren()) do
			if attachment:IsA("Attachment") then
				nameSet[attachment.Name] = true
			end
		end
	end
	return nameSet
end

local function makeRotatedCorner(p: number, p2: number, p3: number, halfSize: Vector3, cframe: CFrame): Vector3 -- 1 equivalent call inferred from this helper
	local vector3 = Vector3.new(p * halfSize.X, p2 * halfSize.Y, p3 * halfSize.Z)
	return cframe * vector3
end

local function growExtentsToIncludePoint(vector: Vector3, vector_2: Vector3, vector_3: Vector3)
	vector = Vector3.new(math.min(vector_3.X, vector.X), math.min(vector_3.Y, vector.Y), math.min(vector_3.Z, vector.Z))

	vector_2 = Vector3.new(
		math.max(vector_3.X, vector_2.X),
		math.max(vector_3.Y, vector_2.Y),
		math.max(vector_3.Z, vector_2.Z)
	)
	return vector, vector_2
end

local function growExtentsToInclude(
	vector3: Vector3,
	vector3_2: Vector3,
	instance,
	inverse: CFrame,
	cframe: CFrame?,
	p: number?
)
	local halfSize = instance.Size / 2

	for i = -1, 1, 2 do
		for j = -1, 1, 2 do
			for k = -1, 1, 2 do
				local rotatedCorner = makeRotatedCorner(i, j, k, halfSize, instance.CFrame) -- inferred equivalent call

				if cframe and p then
					local vector = cframe:Inverse() * rotatedCorner

					local vector3_3 = Vector3.new(vector.X, math.max(p, vector.Y), vector.Z)
					rotatedCorner = cframe * vector3_3
				end

				rotatedCorner = inverse * rotatedCorner
				vector3, vector3_2 = growExtentsToIncludePoint(vector3, vector3_2, rotatedCorner)
			end
		end
	end

	return vector3, vector3_2
end

local function initExtents() -- 3 equivalent calls inferred from this helper
	return Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
end

local function recursiveCalculateExtents(vector3: Vector3, vector3_2: Vector3, instance, inverse: CFrame, p: string?)
	if not p then
		p = ""
	end
	assert(p, "indent is non-nil. Silence type checker.")
	p ..= "  "
	for _, part in pairs(instance:GetChildren()) do
		if part:IsA("BasePart") then
			vector3, vector3_2 = growExtentsToInclude(vector3, vector3_2, part, inverse)
		end
		vector3, vector3_2 = recursiveCalculateExtents(vector3, vector3_2, part, inverse, p)
	end
	return vector3, vector3_2
end

function CharacterUtility.CalculateModelExtents(instance, cframe: CFrame)
	local v, v2 = initExtents() -- inferred equivalent call
	local inverse = cframe:Inverse()
	v, v2 = recursiveCalculateExtents(v, v2, instance, inverse, "  ")
	return v, v2
end

function CharacterUtility.CalculateHeadExtents(instance, cframe: CFrame)
	local v, v2 = initExtents() -- inferred equivalent call
	local head = instance:FindFirstChild("Head")
	if not head then
		return v, v2
	end

	local inverse = cframe:Inverse()

	local v3 = -head.Size.Y / 2

	v, v2 = growExtentsToInclude(v, v2, head, inverse)

	local headAttachments = getHeadAttachments(instance)

	for _, accoutrement in pairs(instance:GetChildren()) do
		if accoutrement:IsA("Accoutrement") then
			local handle = accoutrement:FindFirstChild("Handle")
			if handle then
				local attachment = handle:FindFirstChildWhichIsA("Attachment")

				if not attachment or headAttachments[attachment.Name] then
					v, v2 = growExtentsToInclude(v, v2, handle, inverse, head.CFrame, v3)
				end
			end
		end
	end

	return v, v2
end

function CharacterUtility.CalculateBodyPartsExtents(cframe: CFrame, items)
	local v, v2 = initExtents() -- inferred equivalent call
	local inverse = cframe:Inverse()

	for _, item in pairs(items) do
		v, v2 = growExtentsToInclude(v, v2, item, inverse, cframe)
	end

	return v, v2
end

function CharacterUtility.AllocateDebugExtentParts()
	local parts = {}
	for i = 1, 8 do
		local part = Instance.new("Part")
		part.Parent = workspace
		part.Name = "DebugExtentPart" .. tostring(i)
		part.Shape = Enum.PartType.Ball
		part.Size = Vector3.new(0.25, 0.25, 0.25)
		part.Anchored = true
		part.CanCollide = false
		parts[#parts + 1] = part
	end
	return parts
end

function CharacterUtility.PositionDebugExtentParts(list, vector: Vector3, vector_2: Vector3, cframe: CFrame)
	for i = 0, 1 do
		for j = 0, 1 do
			for k = 0, 1 do
				local index = i + j * 2 + k * 4 + 1
				local x = i == 0 and vector.X or vector_2.X
				local y = j == 0 and vector.Y or vector_2.Y
				local vector3 = Vector3.new(x, y, k == 0 and vector.Z or vector_2.Z)
				list[index].Position = cframe * vector3
			end
		end
	end
end

return CharacterUtility