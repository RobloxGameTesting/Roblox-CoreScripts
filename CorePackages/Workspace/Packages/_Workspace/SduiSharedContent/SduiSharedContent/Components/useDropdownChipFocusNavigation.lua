local GuiService = game:GetService("GuiService")

local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local Responsive = require(parent.Responsive)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)

local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local useBackButtonBinding = SduiSharedUtilities.useBackButtonBinding
local useFocusNavigableSurfaceRegistryConnection = FocusNavigationUtils.useFocusNavigableSurfaceRegistryConnection

local function useDropdownChipFocusNavigation(callback)
	local isDirectional = Responsive.useLastInput() == Responsive.Input.Directional
	local ref = React.useRef(nil)

	local closeMenu = React.useCallback(function()
		callback(false)
		if isDirectional and ref.current then
			GuiService.SelectedCoreObject = ref.current
		end
	end, { isDirectional, callback })

	local state, setState = React.useState(nil)
	local backButtonBinding = useBackButtonBinding(closeMenu)

	useFocusNavigableSurfaceRegistryConnection(state, FocusNavigableSurfaceIdentifierEnum.ContextualMenu, true)

	local selectedCoreObject, setSelectedCoreObject = React.useState(nil)
	local ref2 = React.useRef(nil)
	local setFocusedItemRef = React.useCallback(function(current)
		ref2.current = current
		setSelectedCoreObject(current)
	end, {})
	React.useEffect(function()
		if selectedCoreObject and isDirectional then
			GuiService.SelectedCoreObject = selectedCoreObject
		end
	end, { selectedCoreObject, isDirectional })

	local result = React.useMemo(function()
		return {
			onDescendantFocusChanged = nil,
			getTargets = function()
				local current = ref2.current
				return if current then { current } else {}
			end,
		}
	end, {})
	local callback2 = React.useCallback(function(guiObject)
		local guiObject2 = if guiObject and guiObject:IsA("GuiObject") then guiObject else nil
		setState(guiObject2)
		backButtonBinding(guiObject2)
	end, { backButtonBinding })
	local menuRef = ReactFocusNavigation.useContainerFocusBehavior(result, callback2)

	return {
		chipRef = ref,
		closeMenu = closeMenu,
		menuRef = menuRef,
		setFocusedItemRef = setFocusedItemRef,
	}
end

return useDropdownChipFocusNavigation