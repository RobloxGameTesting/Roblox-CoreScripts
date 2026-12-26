local IAPExperience = script:FindFirstAncestor("IAPExperience")
local parent = IAPExperience.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local BuilderIcons = require(parent.BuilderIcons)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local FFlagPurchasePromptVLOPUpsellMenuFocusNavigation = require(IAPExperience.Flags.FFlagPurchasePromptVLOPUpsellMenuFocusNavigation)

local FocusNavigationUtils =
	if FFlagPurchasePromptVLOPUpsellMenuFocusNavigation then require(parent.FocusNavigationUtils) else nil

local InputHandlers = if FFlagPurchasePromptVLOPUpsellMenuFocusNavigation then require(parent.InputHandlers) else nil

local IconButton = Foundation.IconButton
local Menu = Foundation.Menu
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide

local eventMap = if FFlagPurchasePromptVLOPUpsellMenuFocusNavigation
	then {
		[Enum.KeyCode.ButtonB] = FocusNavigationUtils.FocusNavigationEventNameEnum.NavigateBack,
		[Enum.KeyCode.Escape] = FocusNavigationUtils.FocusNavigationEventNameEnum.NavigateBack,
	}
	else nil

local function ManageRecommendationsMenuView(props)
	local focusRoot
	if FFlagPurchasePromptVLOPUpsellMenuFocusNavigation then
		local onDismiss = props.onDismiss
		local eventHandlers = React.useMemo(function()
			local byNavigateBack = {}
			byNavigateBack[FocusNavigationUtils.FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					onDismiss()
					object:cancel()
				end),
			}
			return byNavigateBack
		end, { onDismiss })

		focusRoot = FocusNavigationUtils.useFocusRoot({
			surfaceIdentifier = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
			isFocusable = props.isOpen,
			isAutoFocusRoot = true,
			eventMap = eventMap,
			eventHandlers = eventHandlers,
		})
	end

	local items = {
		{
			id = "manage-recommendations",
			icon = BuilderIcons.Icon.Gear,
			text = props.label,
			onActivated = props.onItemActivated,
		},
	}

	return React.createElement(Menu, {
		align = PopoverAlign.End,
		items = items,
		isOpen = props.isOpen,
		onPressedOutside = props.onDismiss,
		side = PopoverSide.Bottom,
		size = InputSize.Medium,
		testId = "ManageRecommendationsMenuView",
		ref = if FFlagPurchasePromptVLOPUpsellMenuFocusNavigation then focusRoot else nil,
	}, {
		Anchor = React.createElement(IconButton, {
			icon = BuilderIcons.Icon.ThreeDotsHorizontal,
			size = InputSize.Small,
			variant = ButtonVariant.Utility,
			onActivated = props.onTriggerActivated,
			testId = "ManageRecommendationsMenuView-trigger",
			ref = props.triggerRef,
		}),
	})
end

return ManageRecommendationsMenuView