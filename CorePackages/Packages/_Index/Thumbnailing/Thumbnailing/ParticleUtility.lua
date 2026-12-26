local ParticleUtility = {}

function ParticleUtility.InstanceIsAParticleEffect(instance): boolean
	return instance:IsA("ParticleEmitter") or instance:IsA("Fire") or instance:IsA("Smoke") or instance:IsA("Sparkles")
end

local function recurFastForwardParticles(instance)
	if ParticleUtility.InstanceIsAParticleEffect(instance) then
		instance:FastForward(240)
	end
	local children = instance:GetChildren()
	for _, child in children do
		recurFastForwardParticles(child)
	end
end

function ParticleUtility.FastForwardParticles(instance)
	recurFastForwardParticles(instance)
end

local function findNearestBasePart(instance)
	local parent = instance.Parent
	while parent do
		if parent:IsA("BasePart") then
			return parent
		end

		if parent:IsA("Tool") then
			local handle = parent:FindFirstChild("Handle")
			if handle and handle:IsA("BasePart") then
				return handle
			end
		end

		if parent:IsA("Model") then
			local primaryPart = parent.PrimaryPart
			if primaryPart then
				return primaryPart
			end
		end
		parent = parent.Parent
	end
	return nil
end

local function recurReparentOrphanedEffects(instance)
	if ParticleUtility.InstanceIsAParticleEffect(instance) then
		local parent = instance.Parent
		if parent and not parent:IsA("BasePart") and not parent:IsA("Attachment") then
			local nearestBasePart = findNearestBasePart(instance)
			if nearestBasePart then
				instance.Parent = nearestBasePart
			end
		end
		return
	end

	for _, child in instance:GetChildren() do
		recurReparentOrphanedEffects(child)
	end
end

function ParticleUtility.ReparentOrphanedParticleEffects(instance)
	recurReparentOrphanedEffects(instance)
end

return ParticleUtility