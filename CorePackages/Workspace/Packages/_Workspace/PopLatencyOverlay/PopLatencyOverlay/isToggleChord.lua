local UserInputService = game:GetService("UserInputService")

return function(input, p): boolean
	local v = p or UserInputService

	if input.KeyCode ~= Enum.KeyCode.L then
		return false
	end
	local isKeyDown = v:IsKeyDown(Enum.KeyCode.LeftShift) or v:IsKeyDown(Enum.KeyCode.RightShift)
	local isKeyDown2 = v:IsKeyDown(Enum.KeyCode.LeftMeta)
		or v:IsKeyDown(Enum.KeyCode.RightMeta)
		or v:IsKeyDown(Enum.KeyCode.LeftControl)
		or v:IsKeyDown(Enum.KeyCode.RightControl)
	return isKeyDown and isKeyDown2
end