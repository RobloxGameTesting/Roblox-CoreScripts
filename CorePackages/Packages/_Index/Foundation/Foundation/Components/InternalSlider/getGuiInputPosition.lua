local Foundation = script:FindFirstAncestor("Foundation")

local Wrappers = require(Foundation.Utility.Wrappers)

local GuiService = Wrappers.Services.GuiService

local function getGuiInputPosition(vector2: Vector2, instance)
	local screenGui = instance:FindFirstAncestorWhichIsA("ScreenGui")
	if screenGui then
		if not screenGui.IgnoreGuiInset then
			return vector2
		end

		local v
		if screenGui.ScreenInsets == Enum.ScreenInsets.DeviceSafeInsets then
			v = Enum.ScreenInsets.DeviceSafeInsets
		else
			v = Enum.ScreenInsets.None
		end
		local insetArea = GuiService:GetInsetArea(v)
		return vector2 + insetArea.Min
	end
	return vector2
end

return getGuiInputPosition