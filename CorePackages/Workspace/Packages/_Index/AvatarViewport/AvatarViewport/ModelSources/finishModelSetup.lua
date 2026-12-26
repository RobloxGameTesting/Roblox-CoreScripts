local Types = require(script.Parent.Parent.Types)

local function finishModelSetup(model)
	model:PivotTo(CFrame.new())

	local humanoidRootPart = model:FindFirstChild("HumanoidRootPart")
	if humanoidRootPart and humanoidRootPart:IsA("BasePart") then
		model.PrimaryPart = humanoidRootPart

		humanoidRootPart.Anchored = true
	end

	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local animator = if humanoid then humanoid:FindFirstChildOfClass("Animator") else nil

	if humanoid and not animator then
		local animator2 = Instance.new("Animator")
		animator2.Parent = humanoid
		animator = animator2
	end

	return {
		model = model,
		humanoid = humanoid,
		animator = animator,
	}
end

return finishModelSetup