local GuiService = game:GetService("GuiService")

local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local React = require(parent.React)

local function getSelectionIsOutsideGuiObject(ancestor) -- 2 equivalent calls inferred from this helper
	return GuiService.SelectedCoreObject
		and not GuiService.SelectedCoreObject:IsDescendantOf(ancestor)
		and GuiService.SelectedCoreObject ~= ancestor
end

local function useRedirectFocusIntoGuiObject(p)
	React.useEffect(function()
		local current = p.current
		if current then
			if getSelectionIsOutsideGuiObject(current) then -- inferred equivalent call
				current.Selectable = true
			else
				current.Selectable = false
			end
		end

		local changedConnection = GuiService.Changed:Connect(function(kind)
			if kind == "SelectedCoreObject" then
				local current = p.current
				if current then
					if getSelectionIsOutsideGuiObject(current) then -- inferred equivalent call
						current.Selectable = true
					elseif GuiService.SelectedCoreObject == current then
						current.Selectable = false
						GuiService:Select(current)
					elseif GuiService.SelectedCoreObject and GuiService.SelectedCoreObject:IsDescendantOf(current) then
						current.Selectable = false
					end
				end
			end
		end)

		return function()
			return changedConnection:Disconnect()
		end
	end, {})
end

return useRedirectFocusIntoGuiObject