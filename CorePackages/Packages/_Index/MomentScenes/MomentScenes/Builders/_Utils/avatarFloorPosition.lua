local function heightForCharacter(model)
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart = model:FindFirstChild("HumanoidRootPart")
	if humanoid == nil or humanoidRootPart == nil or not humanoidRootPart:IsA("BasePart") then
		return nil
	end
	local y = humanoid.HipHeight + 0.5 * humanoidRootPart.Size.Y
	if humanoid.RigType == Enum.HumanoidRigType.R6 then
		local leftLeg = model:FindFirstChild("Left Leg")
		if leftLeg ~= nil and leftLeg:IsA("BasePart") then
			y += leftLeg.Size.Y
		end
	end
	return y
end

local function positionOnFloor(model, x: number, cframe: CFrame?)
	local v = cframe or CFrame.new()
	local y = heightForCharacter(model)
	if y == nil then
		model:PivotTo(v * CFrame.new(x, 0, 0) * CFrame.Angles(0, math.pi, 0))
		return
	end
	local humanoidRootPart = model:FindFirstChild("HumanoidRootPart")
	humanoidRootPart.Anchored = true

	model.PrimaryPart = humanoidRootPart
	model:PivotTo(v * CFrame.new(x, y, 0) * CFrame.Angles(0, math.pi, 0))
end

return {
	heightForCharacter = heightForCharacter,
	positionOnFloor = positionOnFloor,
}