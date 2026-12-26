local currentHapticEffect

local function playDragToDeleteHaptic()
	pcall(function()
		if currentHapticEffect == nil then
			local hapticEffect = Instance.new("HapticEffect")
			hapticEffect.Type = Enum.HapticEffectType.UIClick
			hapticEffect.Position = Vector3.zero
			hapticEffect.Radius = 100
			hapticEffect.Parent = workspace
			currentHapticEffect = hapticEffect
		end
		currentHapticEffect:Play()
	end)
end

return playDragToDeleteHaptic