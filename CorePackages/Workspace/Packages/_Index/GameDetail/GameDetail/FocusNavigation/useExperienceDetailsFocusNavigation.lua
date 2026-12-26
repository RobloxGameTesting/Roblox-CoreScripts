local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent

local React = require(parent.React)
local InputHandlers = require(parent.InputHandlers)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiFocusTags = SduiSharedUtilities.SduiFocusTags
local useInitialFocusOnTag = SduiSharedUtilities.useInitialFocusOnTag
local useSelectionOrderTracking = SduiSharedUtilities.useSelectionOrderTracking
local usePageButtonBindings = SduiSharedUtilities.usePageButtonBindings
local useOnNavigateBack = SduiSharedUtilities.useOnNavigateBack
local getSduiFocusActivationStore = SduiSharedUtilities.getSduiFocusActivationStore
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppMediaGalleryGamepadSupport = SharedFlags.FFlagLuaAppMediaGalleryGamepadSupport

local CollectionService = game:GetService("CollectionService")

local v = {
	[Enum.KeyCode.ButtonX] = FocusNavigationEventNameEnum.Play,
	[Enum.KeyCode.ButtonY] =
		if FFlagLuaAppMediaGalleryGamepadSupport then nil else FocusNavigationEventNameEnum.DisplayStatsAndInfo,
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function findTaggedDescendant(tag: string, ref)
	local current = ref.current
	if not current then
		return nil
	end
	for _, instance in CollectionService:GetTagged(tag) do
		if instance:IsDescendantOf(current) then
			return instance
		end
	end
	return nil
end

local function useExperienceDetailsFocusNavigation(callback)
	local ref = React.useRef(nil)
	useInitialFocusOnTag(SduiFocusTags.PrimaryAction, ref)
	useSelectionOrderTracking(ref)

	local focusGuiObject = ReactFocusNavigation.useFocusGuiObject()

	local callback2 = React.useCallback(function()
		getSduiFocusActivationStore().activate(SduiFocusTags.PrimaryAction)
	end, {})

	local callback3 = React.useCallback(function()
		local taggedDescendant = findTaggedDescendant(SduiFocusTags.StatsSection, ref)
		if taggedDescendant then
			focusGuiObject(taggedDescendant)
		end
	end, { focusGuiObject, ref })

	local result = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.Play] = {
				handler = InputHandlers.onRelease(callback2),
			},
			[FocusNavigationEventNameEnum.DisplayStatsAndInfo] =
				if FFlagLuaAppMediaGalleryGamepadSupport then nil else { handler = InputHandlers.onRelease(callback3) },
		}
	end, { callback2, callback3 })

	local pageButtonBindings = usePageButtonBindings(ref, v, result)
	local onNavigateBack = useOnNavigateBack(callback, pageButtonBindings)

	local callback4 = React.useCallback(function(current)
		ref.current = current
		if type(onNavigateBack) == "function" then
			onNavigateBack(current)
		elseif onNavigateBack ~= nil then
			onNavigateBack.current = current
		end
	end, { onNavigateBack })

	return callback4
end

return useExperienceDetailsFocusNavigation