local GuiService = game:GetService("GuiService")

local function toGuiSpace(vector2: Vector2, instance)
	local screenGui = instance:FindFirstAncestorWhichIsA("ScreenGui")
	if screenGui ~= nil and screenGui.IgnoreGuiInset then
		local guiInset = GuiService:GetGuiInset()
		return vector2 + guiInset
	end
	return vector2
end

return toGuiSpace