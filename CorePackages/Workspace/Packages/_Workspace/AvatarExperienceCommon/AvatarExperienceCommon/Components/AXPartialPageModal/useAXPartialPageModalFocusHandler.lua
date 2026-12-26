local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useOverlay = Foundation.Hooks.useOverlay
local useFocusGuiObject = require(parent.ReactFocusNavigation).useFocusGuiObject

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local useFocusNavigableSurfaceRegistryConnection = FocusNavigationUtils.useFocusNavigableSurfaceRegistryConnection
local wasLastInputGamepad = require(parent.RoactUtils).wasLastInputGamepad

return function(p)
	local overlay = useOverlay()

	useFocusNavigableSurfaceRegistryConnection(p.current, FocusNavigableSurfaceIdentifierEnum.CentralOverlay)

	local focusGuiObject = useFocusGuiObject()
	local wasLastInputGamepad2 = wasLastInputGamepad()

	React.useEffect(function()
		if p.current and overlay == nil and wasLastInputGamepad2 then
			task.delay(0.1, function()
				focusGuiObject(p.current)
			end)
		end
	end, { focusGuiObject, overlay, wasLastInputGamepad2 })

	return overlay
end