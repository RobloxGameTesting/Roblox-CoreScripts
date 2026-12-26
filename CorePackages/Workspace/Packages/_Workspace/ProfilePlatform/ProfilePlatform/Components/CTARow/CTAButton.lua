local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local Types = require(ProfilePlatform.Components.CTARow.Types)
local Enums = require(ProfilePlatform.Common.Enums)
local FFlagProfileTradeItemsExposureLogging = require(ProfilePlatform.Flags.FFlagProfileTradeItemsExposureLogging)
local FFlagProfileTradeItemsImpressionLogging = require(ProfilePlatform.Flags.FFlagProfileTradeItemsImpressionLogging)
local useTradeItemsExposureLogger = require(ProfilePlatform.Hooks.useTradeItemsExposureLogger)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local contextualMenuContainsAction = require(ProfilePlatform.Utils.contextualMenuContainsAction)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local FFlagProfileGamepadPrimaryActionFocus = require(ProfilePlatform.Flags.FFlagProfileGamepadPrimaryActionFocus)

local React = require(parent.React)
local useComposedRef = require(parent.ReactUtils).useComposedRef
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local InputHandlers = require(parent.InputHandlers)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useAppFocusRoot = FocusNavigationUtils.useAppFocusRoot

local ContextualMenu = require(ProfilePlatform.Components.CTARow.ContextualMenu)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Button = Foundation.Button
local IconButton = Foundation.IconButton
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior

local function CTAButton(props)
	local state, setState = React.useState(false)
	local tradeItemsExposureLogger
	if FFlagProfileTradeItemsExposureLogging then
		tradeItemsExposureLogger = useTradeItemsExposureLogger()
	end
	local profileAnalyticsContext =
		if FFlagProfileTradeItemsImpressionLogging then useProfileAnalyticsContext() else nil

	local closeMenu = React.useCallback(function()
		setState(false)
	end, {})

	local callback = React.useCallback(function()
		setState(function(flag)
			return not flag
		end)
	end, {})

	local customEventHandlers = React.useMemo(function()
		local byNavigateBack = {}
		byNavigateBack[FocusNavigationEventNameEnum.NavigateBack] = {
			handler = InputHandlers.onRelease(closeMenu),
		}
		return byNavigateBack
	end, { closeMenu })

	local menuRef = useAppFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.ContextualMenu,
		customEventHandlers = customEventHandlers,
		isAutoFocusRoot = true,
		isFocusable = state,
	})
	local ref = React.useRef(nil)

	local menuItem = props.buttonItem.menuItem
	local v
	if FFlagProfileGamepadPrimaryActionFocus then
		local focusOnMount = FocusNavigationUtils.useFocusOnMount()
		local composedRef = useComposedRef(ref, focusOnMount)
		local profileWrapperContext = useProfileWrapperContext()
		if
			props.layoutOrder == 1
			and menuItem.id ~= Enums.ProfileActions.ContextualOverflow
			and profileWrapperContext.headerVariant ~= Enums.ProfileTabVariants.MeTab
		then
			v = composedRef
		else
			v = ref
		end
	end
	local displayValue = menuItem.displayValue
	local icon = displayValue.icon
	local text = displayValue.text
	local contextualMenuItems = props.buttonItem.contextualMenuItems
	local variant = if props.buttonItem.buttonStyle then props.buttonItem.buttonStyle else ButtonVariant.Standard
	local v2 = contextualMenuItems and #contextualMenuItems > 0
	local isDisabled = props.buttonItem.menuItem.isDisabled

	local onActivated = React.useCallback(
		function()
			if
				FFlagProfileTradeItemsExposureLogging
				and menuItem.id == Enums.ProfileActions.ContextualOverflow
				and not state
			then
				tradeItemsExposureLogger()
			end

			if
				FFlagProfileTradeItemsImpressionLogging
				and menuItem.id == Enums.ProfileActions.ContextualOverflow
				and not state
				and contextualMenuContainsAction(contextualMenuItems, Enums.ProfileActions.TradeItems)
			then
				profileAnalyticsContext.fireAnalyticsEvent(EventNames.ContextualMenuTradeItemsImpression, {
					buttonSurface = Enums.ButtonSurface.ContextualMenu,
				})
			end
			if v2 then
				if not state then
					menuItem.onActivated()
				end
				callback()
			else
				menuItem.onActivated()
			end
		end,
		{
			v2,
			state,
			menuItem.id,
			menuItem.onActivated,
			callback,
			if FFlagProfileTradeItemsExposureLogging then tradeItemsExposureLogger else nil,
			if FFlagProfileTradeItemsImpressionLogging then profileAnalyticsContext else nil,
			if FFlagProfileTradeItemsImpressionLogging then contextualMenuItems else nil,
		}
	)

	local autoxy = icon ~= nil and text == nil

	local button
	if autoxy then
		button = React.createElement(IconButton, {
			icon = icon,
			LayoutOrder = props.layoutOrder,
			onActivated = onActivated,
			variant = ButtonVariant.Standard,
			ref = if FFlagProfileGamepadPrimaryActionFocus then v else ref,
			isDisabled = isDisabled,
		})
	else
		button = React.createElement(Button, {
			text = text,
			icon = icon,
			onActivated = onActivated,
			fillBehavior = FillBehavior.Fill,
			variant = variant,
			isLoading = props.buttonItem.isLoading,
			LayoutOrder = props.layoutOrder,
			ref = if FFlagProfileGamepadPrimaryActionFocus then v else ref,
			isDisabled = isDisabled,
		})
	end

	return React.createElement(View, {
		tag = { ["auto-xy"] = autoxy, ["fill auto-y"] = not autoxy },
		LayoutOrder = props.layoutOrder,
	}, {
		Button = button,
		ContextualMenu = if v2
			then React.createElement(ContextualMenu, {
				isOpen = state,
				menuItems = contextualMenuItems,
				anchorRef = ref,
				menuRef = menuRef,
				closeMenu = closeMenu,
				align = props.align,
			})
			else nil,
	})
end

return CTAButton