local GuiService = game:GetService("GuiService")

local AvatarExperienceTimedOptions = script:FindFirstAncestor("AvatarExperienceTimedOptions")
local parent = AvatarExperienceTimedOptions.Parent

local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)

local PopoverFocusRestorationContext = require(script.Parent.PopoverFocusRestorationContext)

local FFlagAXTimedOptionsPopoverSkipFocusOnCursor = AvatarExperienceFlags.FFlagAXTimedOptionsPopoverSkipFocusOnCursor

local useFocusNavigableSurfaceRegistryConnection = FocusNavigationUtils.useFocusNavigableSurfaceRegistryConnection
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local getFirstFocusableDescendant = FocusNavigationUtils.getFirstFocusableDescendant
local useLastInputMode = FocusNavigationUtils.useLastInputMode

local v = { [Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack }

local function useWearTimePopoverFocusNavigationBindings(callback, flag: boolean, p)
	local ref = React.useRef(nil)
	local current, setCurrent = React.useState(false)
	local popoverFocusRestoration = React.useContext(PopoverFocusRestorationContext)

	React.useEffect(function()
		setCurrent(flag)
	end, { flag })

	useFocusNavigableSurfaceRegistryConnection(
		ref and ref.current,
		FocusNavigableSurfaceIdentifierEnum.PopUp,
		current
	)

	local lastInputMode = if FFlagAXTimedOptionsPopoverSkipFocusOnCursor then useLastInputMode() else nil
	local ref2 = React.useRef(false)
	React.useEffect(function()
		local flag = not FFlagAXTimedOptionsPopoverSkipFocusOnCursor or lastInputMode == "Focus"
		if current and not ref2.current then
			if flag then
				local refCurrent = ref.current
				if refCurrent and refCurrent:IsDescendantOf(game) then
					local firstFocusableDescendant = getFirstFocusableDescendant(refCurrent)
					if firstFocusableDescendant then
						GuiService.SelectedCoreObject = firstFocusableDescendant
					end
				end
			end
		elseif not current and ref2.current and popoverFocusRestoration and flag then
			local current2 = p and p.current
			if current2 and current2:IsDescendantOf(game) then
				GuiService.SelectedCoreObject = current2
			end
		end
		ref2.current = current
	end, { current, popoverFocusRestoration, p, lastInputMode })

	local eventMap = ReactFocusNavigation.useEventMap(v, ref)
	local byNavigateBack = React.useMemo(function()
		local byNavigateBack = {}
		byNavigateBack[FocusNavigationEventNameEnum.NavigateBack] = {
			handler = InputHandlers.onRelease(function(p)
				p.cancelled = true
				callback()
			end),
		}
		return byNavigateBack
	end, { callback })

	return ReactFocusNavigation.useEventHandlerMap(byNavigateBack, eventMap)
end

return useWearTimePopoverFocusNavigationBindings