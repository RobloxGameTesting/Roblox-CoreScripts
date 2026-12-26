local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local BuilderIcons = require(parent.BuilderIcons)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local InputHandlers = require(parent.InputHandlers)
local Localization = require(parent.Localization)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local Image = BuilderIcons.Icon.Image
local FrameVideoCamera = BuilderIcons.Icon.FrameVideoCamera

local useLocalization = Localization.Hooks.useLocalization
local useToggleState = MomentsCommon.Hooks.useToggleState
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useFocusOnMount = FocusNavigationUtils.useFocusOnMount
local useFocusRoot = FocusNavigationUtils.useFocusRoot

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local options = {
	gallery = "Feature.Captures.Title.Gallery",
	myAvatars = "Feature.Avatar.Label.Title.MyAvatars",
}

local function useCreationMenuViewModel(data)
	local localization = useLocalization(options)
	local toggleState = useToggleState()
	local disable = toggleState.disable

	local eventHandlers = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					disable()
					object:cancel()
				end),
			},
		}
	end, { disable })
	local focusRoot = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.ContextualMenu,
		isFocusable = toggleState.enabled,
		isAutoFocusRoot = true,
		shouldRestoreFocus = false,
		eventMap = eventMap,
		eventHandlers = eventHandlers,
	})
	local defaultFocusBehavior, menuRef = ReactFocusNavigation.useDefaultFocusBehavior(focusRoot)
	local ref = useFocusOnMount(defaultFocusBehavior)

	local onToggle = React.useCallback(
		function()
			if data.onTriggerActivated ~= nil then
				data.onTriggerActivated()
			end
			if toggleState.enabled then
				toggleState.disable()
			else
				toggleState.enable()
			end
		end,
		{
			data.onTriggerActivated,
			toggleState.enabled,
			toggleState.enable,
			toggleState.disable,
		}
	)

	local onActivated = React.useCallback(function()
		toggleState.disable()
		data.onCreateFromCaptures()
	end, { toggleState.disable, data.onCreateFromCaptures })

	local onActivated2 = React.useCallback(function()
		toggleState.disable()
		data.onCreateFromAvatar()
	end, { toggleState.disable, data.onCreateFromAvatar })

	local items = React.useMemo(function()
		return {
			{
				id = "gallery",
				icon = Image,
				ref = ref,
				text = localization.gallery,
				onActivated = onActivated,
			},
			{
				id = "myAvatars",
				icon = FrameVideoCamera,
				text = localization.myAvatars,
				onActivated = onActivated2,
			},
		}
	end, { localization, onActivated, onActivated2, ref })

	return {
		isOpen = toggleState.enabled,
		items = items,
		menuRef = menuRef,
		onToggle = onToggle,
		onPressedOutside = disable,
	}
end

return useCreationMenuViewModel