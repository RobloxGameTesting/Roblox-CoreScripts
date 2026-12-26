local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local useFocusGuiObject = ReactFocusNavigation.useFocusGuiObject
local inputModeStore = Responsive.GetInputModeStore(false)

local FFlagLuaSupportMicroGamepadPreferredInput = require(parent.SharedFlags).FFlagLuaSupportMicroGamepadPreferredInput

local function useFocusOnMountEffect(p, value: number?)
	local focusGuiObject = useFocusGuiObject()
	local isSpatial = Responsive.useIsSpatial()

	React.useEffect(function()
		local duration = value or 0
		local thread = task.delay(duration, function()
			local isDirectional = inputModeStore.getLastInputType(false) == Responsive.Input.Directional
			local isGamepad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
				or FFlagLuaSupportMicroGamepadPreferredInput
					and UserInputService.PreferredInput == Enum.PreferredInput.MicroGamepad

			local v = isGamepad or isDirectional

			if p.current and v and focusGuiObject and not isSpatial then
				local selectedCoreObject = GuiService.SelectedCoreObject
				local v2 = selectedCoreObject == p.current
					or selectedCoreObject and selectedCoreObject:IsDescendantOf(p.current)
				if not v2 and p.current:IsDescendantOf(game) then
					focusGuiObject(p.current)
				end
			end
		end)

		return function()
			task.cancel(thread)
		end
	end, {})
end
return useFocusOnMountEffect