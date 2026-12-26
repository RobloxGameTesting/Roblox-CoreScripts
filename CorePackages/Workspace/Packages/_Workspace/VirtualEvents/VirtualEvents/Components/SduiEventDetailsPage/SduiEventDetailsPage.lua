local VirtualEvents = script:FindFirstAncestor("VirtualEvents")
local parent = VirtualEvents.Parent

local IXPService = game:GetService("IXPService")
local fireEventDetailsPageVisit = require(VirtualEvents.Analytics.fireEventDetailsPageVisit)
local fetchEventDetailsPage = require(script.Parent.fetchEventDetailsPage)
local getEventDetailsPageKey = require(script.Parent.getEventDetailsPageKey)
local EventDetailsFeedSkeleton = require(script.Parent.EventDetailsFeedSkeleton)
local EventDetailsFullBleedSkeleton = require(script.Parent.EventDetailsFullBleedSkeleton)
local EventDetailsActionBarSkeleton = require(script.Parent.EventDetailsActionBarSkeleton)
local Navigation = require(parent.Navigation)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local React = require(parent.React)
local useNavigation = require(parent.Navigation).useNavigation
local useRouteName = require(parent.Navigation).useRouteName
local useNavigationFocus = require(parent.Navigation).useNavigationFocus
local useDeviceType = require(parent.RobloxAppHooks).useDeviceType
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiPageEntryPoint = SduiSharedUtilities.SduiPageEntryPoint
local SduiFeatureEntryPoint = SduiSharedUtilities.SduiFeatureEntryPoint
local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer
local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage
local DeviceType = RobloxAppEnums.DeviceType
local FFlagLuaAppSduiEventDetailsLogExposure = require(parent.SharedFlags).FFlagLuaAppSduiEventDetailsLogExposure
local FFlagLuaAppSduiEventDetailsCenterSheet = require(parent.SharedFlags).FFlagLuaAppSduiEventDetailsCenterSheet

local FFlagLuaAppSduiEventDetailsActionBarInFeed = require(parent.SharedFlags).FFlagLuaAppSduiEventDetailsActionBarInFeed
local FStringLuaAppSduiEventDetailsIxpLayer = require(parent.SharedFlags).FStringLuaAppSduiEventDetailsIxpLayer
local FFlagSduiPageEntryUseSharedHooks = require(parent.SharedFlags).FFlagSduiPageEntryUseSharedHooks

local FFlagLuaAppSduiEventDetailsSheetFocusNavigation = require(parent.SharedFlags).FFlagLuaAppSduiEventDetailsSheetFocusNavigation

local function getFromPropsOrNavigationParams(props, key: string) -- 4 equivalent calls inferred from this helper
	local param = props.navigation and props.navigation.getParam("extraProps")
	return props[key] or param and param[key]
end

local function fn(eventDetailsPageKey: string, p: string): string -- 1 equivalent call inferred from this helper
	return eventDetailsPageKey .. "_" .. p
end

local function SduiEventDetailsPage(props)
	local tokens = useTokens()

	local virtualEventId = getFromPropsOrNavigationParams(props, "eventId") -- inferred equivalent call
		or props.navigation and props.navigation.getParam("detail")
	local universeId = getFromPropsOrNavigationParams(props, "universeId") -- inferred equivalent call
	local channel = getFromPropsOrNavigationParams(props, "referralSource") -- inferred equivalent call

	local eventDetailsPageKey = getEventDetailsPageKey(virtualEventId)

	local pageTimer = React.useMemo(function()
		return getFromPropsOrNavigationParams(props, "pageTimer") or SduiLoadTimer.createLoadTimer(AppPage.EventDetails) -- inferred equivalent call
	end, {})

	local navigation = useNavigation()
	local routeName = useRouteName()
	local navigationFocus = useNavigationFocus()
	local isDesktop
	if FFlagLuaAppSduiEventDetailsCenterSheet then
		local deviceType = useDeviceType()
		isDesktop = deviceType == DeviceType.Desktop or deviceType == DeviceType.Tablet
	end

	local callback = React.useCallback(function()
		if routeName == AppPage.EventDetails and navigationFocus then
			navigation.goBack()
		end
	end, { navigation, routeName, navigationFocus })

	local v = false
	local onClose = callback
	local v2
	local ref
	if FFlagLuaAppSduiEventDetailsSheetFocusNavigation then
		local state, setState = React.useState(false)
		v = state
		local callback2 = React.useCallback(function()
			setState(true)
		end, {})
		v2 = callback2
		React.useEffect(function()
			if not navigationFocus then
				setState(false)
			end
		end, { navigationFocus })
		onClose = React.useCallback(function()
			setState(false)
			callback()
		end, { callback })
		local useEventDetailsSheetFocusNavigation = require(script.Parent.useEventDetailsSheetFocusNavigation)
		local eventDetailsSheetFocusNavigation = useEventDetailsSheetFocusNavigation(callback2, navigationFocus)
		local ref2 = React.useRef(nil)
		local callback3 = React.useCallback(function(current)
			if current and ref2.current and current ~= ref2.current then
				setState(false)
			end
			if current then
				ref2.current = current
			end
		end, {})
		local ReactUtils = require(parent.ReactUtils)
		ref = ReactUtils.useComposedRef(eventDetailsSheetFocusNavigation, callback3)
	end

	React.useEffect(function()
		if virtualEventId then
			fetchEventDetailsPage(virtualEventId, pageTimer)
		end
	end, { virtualEventId, pageTimer })

	React.useEffect(function()
		if virtualEventId and FFlagLuaAppSduiEventDetailsLogExposure then
			IXPService:LogFlagLinkedUserLayerExposure(FStringLuaAppSduiEventDetailsIxpLayer)
		end
	end, { virtualEventId })

	React.useEffect(function()
		if virtualEventId then
			fireEventDetailsPageVisit({
				virtualEventId = virtualEventId,
				universeId = tostring(universeId or ""),
				channel = channel or "link",
			})
		end
	end, { virtualEventId })

	local ref2 = React.useRef(nil)

	if virtualEventId == nil then
		return nil
	end

	return React.createElement(
		Foundation.Sheet.Root,
		{
			isOpen =
				if FFlagLuaAppSduiEventDetailsSheetFocusNavigation then navigationFocus and not v else navigationFocus,

			snapPoints = { 1 },
			displaySize = Foundation.Enums.DialogSize.Large,
			preferCenterSheet = isDesktop,
			centerSheetHeight = if FFlagLuaAppSduiEventDetailsCenterSheet then 1 else nil,
			onClose = onClose,
			ref = ref,
		},
		{
			FullBleed = React.createElement(
				Foundation.Sheet.FullBleed,
				{ aspectRatio = 16 / 9 },
				{
					FullBleedContent = React.createElement(SduiFeatureEntryPoint, {
						appPage = AppPage.EventDetails,
						configKey = eventDetailsPageKey,
						identifier = "event_details_sheet_full_bleed",
						loadingSlot = React.createElement(EventDetailsFullBleedSkeleton),
						shouldDisplayError = false,
						Size = UDim2.fromScale(1, 1),
						AutomaticSize = Enum.AutomaticSize.None,
					}),
				}
			),
			Content = React.createElement(
				Foundation.Sheet.Content,
				{ scrollingFrameRef = ref2 },
				React.createElement(SduiPageEntryPoint, {
					appPage = AppPage.EventDetails,
					configKey = eventDetailsPageKey,
					identifier = FFlagSduiPageEntryUseSharedHooks and "event_details_feed"
						or fn(eventDetailsPageKey, "event_details_feed"), -- inferred equivalent call

					onCloseActivated = if FFlagLuaAppSduiEventDetailsSheetFocusNavigation then v2 else nil,
					pageTimer = pageTimer,
					includeNavigationHeaderBar = false,
					backgroundStyle = tokens.Color.None,
					disableRootPadding = true,
					scrollingFrameRef = ref2,
					snackbarPortalLayoutOrder = 2147483647,
					loadingSlot = React.createElement(EventDetailsFeedSkeleton),
				})
			),

			Actions = if FFlagLuaAppSduiEventDetailsActionBarInFeed
				then nil
				else React.createElement(
					Foundation.Sheet.Actions,
					nil,
					React.createElement(SduiFeatureEntryPoint, {
						appPage = AppPage.EventDetails,
						configKey = eventDetailsPageKey,
						identifier = "event_details_action_bar",
						loadingSlot = React.createElement(EventDetailsActionBarSkeleton),
						shouldDisplayError = false,
					})
				),
		}
	)
end

return React.memo(SduiEventDetailsPage)