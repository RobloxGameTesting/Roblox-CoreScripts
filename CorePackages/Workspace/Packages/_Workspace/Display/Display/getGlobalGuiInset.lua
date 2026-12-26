local GuiService = game:GetService("GuiService")

local function getGlobalGuiInset()
	local topLeftInset, bottomRightInset = GuiService:GetGuiInset()
	return {
		top = topLeftInset.Y,
		left = topLeftInset.X,
		bottom = bottomRightInset.Y,
		right = bottomRightInset.X,
	}
end

return getGlobalGuiInset