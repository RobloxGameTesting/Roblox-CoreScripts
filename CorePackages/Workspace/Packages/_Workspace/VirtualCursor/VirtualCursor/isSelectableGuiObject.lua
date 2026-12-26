local parent = script.Parent
local parent2 = parent.Parent

local FFlagLuaAppGamepadSelectionRespectsInteractable = require(parent2.SharedFlags).FFlagLuaAppGamepadSelectionRespectsInteractable

local function isSelectableGuiObject(instance): boolean
	if not instance:IsA("GuiButton") and not instance:IsA("TextBox") then
		return false
	end
	if not instance.Active or not instance.Selectable then
		return false
	end
	if instance.AbsoluteSize.Magnitude == 0 then
		return false
	end
	if FFlagLuaAppGamepadSelectionRespectsInteractable then
		local instance2 = instance
		while instance2 do
			if instance2:IsA("GuiObject") then
				if not instance2.Interactable then
					return false
				end
			elseif not instance2:IsA("Folder") then
				break
			end
			instance2 = instance2.Parent
		end
	end
	return true
end

return isSelectableGuiObject