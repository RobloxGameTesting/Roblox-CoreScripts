local currentHapticEffect

local function playReactionHoverHaptic()
	pcall(function()
		if currentHapticEffect == nil then
			local hapticEffect = Instance.new("HapticEffect")
			hapticEffect.Type = Enum.HapticEffectType.UIHover
			hapticEffect.Position = Vector3.zero
			hapticEffect.Radius = 100
			hapticEffect.Parent = workspace
			currentHapticEffect = hapticEffect
		end
		currentHapticEffect:Play()
	end)
end

return playReactionHoverHaptic