local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local React = require(parent.React)

local useFocusNavigableSurfaceRegistryConnection = require(parent.FocusNavigationUtils).useFocusNavigableSurfaceRegistryConnection
local FocusNavigableSurfaceIdentifierEnum = require(parent.FocusNavigationUtils).FocusNavigableSurfaceIdentifierEnum

local function Overlay(p)
	local state, ref = React.useState(nil)

	useFocusNavigableSurfaceRegistryConnection(state, FocusNavigableSurfaceIdentifierEnum.CentralOverlay)
	local clone = table.clone(p)
	clone.ref = ref
	clone.SelectionGroup = true
	clone.SelectionBehaviorDown = Enum.SelectionBehavior.Stop
	clone.SelectionBehaviorUp = Enum.SelectionBehavior.Stop
	clone.SelectionBehaviorRight = Enum.SelectionBehavior.Stop
	clone.SelectionBehaviorLeft = Enum.SelectionBehavior.Stop
	return React.createElement("Frame", clone)
end

return Overlay