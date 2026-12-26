local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent
local React = require(parent.React)
local InputHandlers = require(parent.InputHandlers)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceWrapper = FocusNavigationUtils.FocusNavigableSurfaceWrapper
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local FFlagAXFixPPEV2ConsoleSidebarNav = require(AvatarExperienceProfilePictureEditor.Flags.FFlagAXFixPPEV2ConsoleSidebarNav)

local function FocusNavigatorWrapper(props)
	return React.createElement(FocusNavigableSurfaceWrapper, {
		surfaceIdentifier = if FFlagAXFixPPEV2ConsoleSidebarNav
			then FocusNavigableSurfaceIdentifierEnum.SubRouterView
			else FocusNavigableSurfaceIdentifierEnum.PopUp,
		isIsolated = not FFlagAXFixPPEV2ConsoleSidebarNav,
		customEventHandlers = {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					props.onClose()
					object:cancel()
				end),
			},
		},
	}, props.children)
end

return FocusNavigatorWrapper