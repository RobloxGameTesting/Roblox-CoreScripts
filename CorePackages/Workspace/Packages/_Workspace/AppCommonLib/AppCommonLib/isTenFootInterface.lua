local GuiService = game:GetService("GuiService")

local function isTenFootInterface(): boolean
	return GuiService:IsTenFootInterface()
end

return isTenFootInterface