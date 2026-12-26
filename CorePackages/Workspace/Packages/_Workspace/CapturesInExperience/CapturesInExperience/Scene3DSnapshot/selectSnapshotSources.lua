local vectors = {
	Vector3.one,
	Vector3.new(1, 1, -1),
	Vector3.new(1, -1, 1),
	Vector3.new(1, -1, -1),
	Vector3.new(-1, 1, 1),
	Vector3.new(-1, 1, -1),
	Vector3.new(-1, -1, 1),
	Vector3.new(-1, -1, -1),
}

local function isCharacter(model): boolean -- 1 equivalent call inferred from this helper
	return model:IsA("Model") and model:FindFirstChildOfClass("Humanoid") ~= nil
end

local function selectSnapshotSources(data)
	local position = data.cameraCFrame.Position
	local inverse = data.cameraCFrame:Inverse()
	local fovMargin = math.rad(data.fovMargin)
	local angle = math.rad(data.fieldOfView * 0.5)
	local v = math.atan(math.tan(angle) * data.aspect)
	local v2 = math.tan(math.min(angle + fovMargin, math.rad(88)))
	local v3 = math.tan(math.min(v + fovMargin, math.rad(88)))

	local function isInView(descendant): boolean
		local halfSize = descendant.Size * 0.5
		local cframe = descendant.CFrame
		local count = 0
		local count2 = 0
		local count3 = 0
		local count4 = 0
		local count5 = 0
		local count6 = 0

		for _, vector in vectors do
			local vector_2 = inverse * (cframe * (halfSize * vector))
			local v = -vector_2.Z
			local product = v * v3
			local product2 = v * v2
			if v <= 0 then
				count += 1
			end
			if v > data.maxDepth then
				count2 += 1
			end
			if product < vector_2.X then
				count3 += 1
			end
			if product < -vector_2.X then
				count4 += 1
			end
			if product2 < vector_2.Y then
				count5 += 1
			end
			if product2 < -vector_2.Y then
				count6 += 1
			end
		end
		local len = #vectors
		local flag = count == len or count2 == len or count3 == len or count4 == len or count5 == len or count6 == len
		return not flag or (descendant.Position - position).Magnitude - halfSize.Magnitude <= data.nearRadius
	end

	local function nearestCharacter(descendant)
		local parent = descendant.Parent
		while parent ~= nil and parent ~= data.root do
			if isCharacter(parent) then -- inferred equivalent call
				return parent
			end
			parent = parent.Parent
		end
		return nil
	end

	local descendants = {}
	local characters = {}
	local set = {}

	local function addCharacter(character) -- 2 equivalent calls inferred from this helper
		if not set[character] then
			set[character] = true
			table.insert(characters, character)
		end
	end

	if data.localCharacter ~= nil then
		addCharacter(data.localCharacter) -- inferred equivalent call
	end

	for _, descendant in data.root:GetDescendants() do
		if descendant:IsA("BasePart") and not descendant:IsA("Terrain") and isInView(descendant) then
			local parent = nearestCharacter(descendant)
			if parent ~= nil then
				addCharacter(parent) -- inferred equivalent call
			else
				set[descendant] = true
				table.insert(descendants, descendant)
			end
		end
	end

	local function isUnderCandidate(p): boolean -- 2 equivalent calls inferred from this helper
		local parent = p.Parent
		while parent ~= nil and parent ~= data.root do
			if set[parent] then
				return true
			end
			parent = parent.Parent
		end
		return false
	end

	local looseParts = {}
	for _, descendant in descendants do
		if not isUnderCandidate(descendant) then -- inferred equivalent call
			table.insert(looseParts, descendant)
		end
	end
	local characters2 = {}
	for _, character in characters do
		if not isUnderCandidate(character) then -- inferred equivalent call
			table.insert(characters2, character)
		end
	end

	return {
		looseParts = looseParts,
		characters = characters2,
	}
end

return selectSnapshotSources