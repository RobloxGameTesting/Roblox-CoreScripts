local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Navigation = require(parent.Navigation)
local Drawer = require(parent.Drawer)
local RoactUtils = require(parent.RoactUtils)
local SignalsReact = require(parent.SignalsReact)
local StreamNotifications = require(parent.StreamNotifications)
local sendCoachmarkImpression = require(SduiSharedContent.Analytics.sendCoachmarkImpression)
local SharedFlags = require(parent.SharedFlags)
local FFlagPromptsCoachmarkImpressionOnShow = SharedFlags.FFlagPromptsCoachmarkImpressionOnShow
local defineFastFlag = game:DefineFastFlag("LuaAppUseNavFocusInSduiCoachmark", false)
local defineFastFlag2 = game:DefineFastFlag("LuaAppCoachmarkImpression", false)
local defineFastFlag3 = game:DefineFastFlag("LuaAppHideSduiCoachmarkWhenFlyoutOpen", false)

local defineFastFlag4 = game:DefineFastFlag("LuaAppHideSduiCoachmarkWhenCentralOverlayOpen", false)

local defineFastFlag5 = game:DefineFastFlag("LuaAppHideSduiCoachmarkWhenNotificationStreamOpen", false)
local FFlagEnableOnScreenAPIIntegration = require(parent.SharedFlags).FFlagEnableOnScreenAPIIntegration

local useIsRouteOnScreen = require(parent.RobloxAppNavigation).useIsRouteOnScreen

local Coachmark = Foundation.Coachmark
local useNavigationFocus = Navigation.useNavigationFocus
local useDrawerVisible = Drawer.Hooks.useDrawerVisible
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useSignalState = SignalsReact.useSignalState
local StreamNotificationStore = StreamNotifications.StreamNotificationStore

local CollectionService = game:GetService("CollectionService")

local function SduiCoachmark(props)
	local ref = React.useRef(nil)
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(false)

	local v
	if defineFastFlag and FFlagEnableOnScreenAPIIntegration then
		v = useIsRouteOnScreen()
	elseif defineFastFlag then
		v = useNavigationFocus()
	end

	local drawerVisible = if defineFastFlag3 then useDrawerVisible() else false

	local v2 = if defineFastFlag4
		then useSelector(function(p)
			return p.CentralOverlay.OverlayType ~= nil
		end)
		else nil

	local signalState = if defineFastFlag5 then useSignalState(StreamNotificationStore.getStreamPresented) else nil

	React.useEffect(function()
		local function onTagAdded(guiObject) -- 1 equivalent call inferred from this helper
			if not guiObject:IsA("GuiObject") then
				return
			end
			ref.current = guiObject
			setState2(true)
		end

		local function onTagRemoved(_)
			ref.current = nil
			setState2(false)
		end

		local instances = CollectionService:GetTagged(props.collectionServiceAnchorTag)
		for _, guiObject in instances do
			if guiObject:IsA("GuiObject") then
				onTagAdded(guiObject) -- inferred equivalent call
				break
			end
		end

		local connection = CollectionService:GetInstanceAddedSignal(props.collectionServiceAnchorTag)
			:Connect(onTagAdded)
		local connection2 = CollectionService:GetInstanceRemovedSignal(props.collectionServiceAnchorTag)
			:Connect(onTagRemoved)

		return function()
			connection:Disconnect()
			connection2:Disconnect()
		end
	end, { props.collectionServiceAnchorTag })

	local onClose = React.useCallback(function()
		setState(true)
		if props.onClose then
			props.onClose()
		end
	end, { props.onClose })

	if defineFastFlag2 or FFlagPromptsCoachmarkImpressionOnShow then
		local ref2 = React.useRef(false)

		local v3 = state2
			and not state
			and not (defineFastFlag and not v)
			and not (defineFastFlag3 and drawerVisible)
			and not (defineFastFlag4 and v2)
			and not (defineFastFlag5 and signalState)

		React.useEffect(
			function()
				if not v3 or ref2.current then
					return
				end

				if FFlagPromptsCoachmarkImpressionOnShow and props.onShown then
					props.onShown()
				end

				if defineFastFlag2 then
					local media = props.media
					local flag = media ~= nil
					if typeof(media) == "table" and next(media) == nil then
						flag = false
					end
					sendCoachmarkImpression(props.collectionServiceAnchorTag, flag)
				end

				ref2.current = true
			end,
			{
				v3,
				props.collectionServiceAnchorTag,
				props.media,
				if FFlagPromptsCoachmarkImpressionOnShow then props.onShown else nil,
			}
		)

		if not v3 then
			return nil
		end
	elseif
		not state2
		or state
		or defineFastFlag and not v
		or defineFastFlag3 and drawerVisible
		or defineFastFlag4 and v2
		or defineFastFlag5 and signalState
	then
		return nil
	end

	return React.createElement(Coachmark, {
		title = props.title,
		text = props.body,
		isOpen = if defineFastFlag then true else state2 and not state,
		side = props.side,
		align = props.align,
		anchorRef = ref,
		onClose = onClose,
		actions = props.actions,
		media = props.media,
		testId = props.testId,
	})
end

return React.memo(SduiCoachmark)