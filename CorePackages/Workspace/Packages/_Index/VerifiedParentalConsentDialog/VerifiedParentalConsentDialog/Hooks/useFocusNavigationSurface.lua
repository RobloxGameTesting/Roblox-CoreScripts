local GuiService = game:GetService("GuiService")
local VerifiedParentalConsentDialog = script:FindFirstAncestor("VerifiedParentalConsentDialog")
local parent = VerifiedParentalConsentDialog.Parent
local React = require(parent.React)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceRegistry = FocusNavigationUtils.FocusNavigableSurfaceRegistry
local useRegisterFocusNavigableSurface = FocusNavigableSurfaceRegistry.useRegisterFocusNavigableSurface
local useDeRegisterFocusNavigableSurface = FocusNavigableSurfaceRegistry.useDeRegisterFocusNavigableSurface
local useLastInputMethod = FocusNavigationUtils.useLastInputMethod
local useAutoFocus = FocusNavigationUtils.useAutoFocus
local useDescendantHasFocus = FocusNavigationUtils.useDescendantHasFocus

local function useFocusNavigationSurface(p)
	local state, setState = React.useState(nil)
	local registerFocusNavigableSurface = useRegisterFocusNavigableSurface()
	local deRegisterFocusNavigableSurface = useDeRegisterFocusNavigableSurface()
	local autoFocus = useAutoFocus({ state }, 0.1)
	local descendantHasFocus = useDescendantHasFocus(state)
	local lastInputMethod = useLastInputMethod()

	React.useEffect(function()
		if state then
			registerFocusNavigableSurface(p.focusNavigableSurfaceIdentifier, state)
			GuiService:AddSelectionParent(p.selectionGroupName, state)
		else
			deRegisterFocusNavigableSurface(p.focusNavigableSurfaceIdentifier, state)

			GuiService:RemoveSelectionGroup(p.selectionGroupName)
			GuiService.SelectedCoreObject = nil
		end

		return function()
			deRegisterFocusNavigableSurface(p.focusNavigableSurfaceIdentifier, state)

			GuiService:RemoveSelectionGroup(p.selectionGroupName)
			GuiService.SelectedCoreObject = nil
		end
	end, { state, p.focusNavigableSurfaceIdentifier, p.selectionGroupName })

	local v = (lastInputMethod == "Gamepad" or lastInputMethod == "Keyboard") and state and not descendantHasFocus

	React.useEffect(function()
		local result
		if v then
			result = autoFocus()
		end
		return function()
			if result then
				result.cancel()
			end
		end
	end, { v, autoFocus })

	return setState
end
return useFocusNavigationSurface