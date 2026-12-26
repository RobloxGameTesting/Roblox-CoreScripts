local parent = script:FindFirstAncestor("VirtualCursorModular").Parent
local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppGamepadSelectionRespectsInteractable = SharedFlags.FFlagLuaAppGamepadSelectionRespectsInteractable
local FFlagVirtualCursorInputSink = SharedFlags.FFlagVirtualCursorInputSink

local function isSelectableGuiObject(instance, flag: boolean?): boolean
	if not instance:IsA("GuiButton") and not instance:IsA("TextBox") then
		return false
	end
	local v = if FFlagVirtualCursorInputSink and flag then instance.Interactable else instance.Active
	if not instance.Visible or not v or not instance.Selectable then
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