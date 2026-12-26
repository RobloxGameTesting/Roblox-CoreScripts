local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local EnumScreens = require(AppChat.EnumScreens)
local GetTopBarStore = require(AppChat.Stores.GetTopBarStore)
local SearchRow = require(parent.SocialCommon.SearchRow)

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useSignalBinding = SignalsReact.useSignalBinding
local useSignalState = SignalsReact.useSignalState
local useLocalization = require(parent.Localization).Hooks.useLocalization

local useTelemetry = require(AppChat.Telemetry.useTelemetry)
local ChatLandingTelemetryLayer = require(AppChat.Telemetry.Layers.ChatLandingTelemetryLayer)
local ChatLandingTelemetryEvents = require(AppChat.Components.ChatLanding.ChatLandingTelemetryEvents)

local function getFilterText(p)
	return GetTopBarStore(p).getScreenTopBar(EnumScreens.ChatLanding)(p).filterText or ""
end

local function getShouldAutoFocus(p)
	return GetTopBarStore(p).getScreenTopBar(EnumScreens.ChatLanding)(p).shouldAutoFocusCenter or false
end

local function ChatLandingSearchRow(props)
	local hasExit = props.hasExit ~= false
	local reportFocusAsSearchEntry = props.reportFocusAsSearchEntry
	local setScreenTopBar = GetTopBarStore(false).setScreenTopBar

	local text = useSignalBinding(getFilterText)
	local shouldAutoFocus = useSignalState(getShouldAutoFocus)

	local telemetry = useTelemetry(ChatLandingTelemetryLayer.Context)
	local localization = useLocalization({
		cancelText = "Feature.Chat.Action.Cancel",
		placeholder = "Feature.Chat.Label.SearchWord",
	})

	React.useEffect(function()
		if shouldAutoFocus then
			setScreenTopBar(EnumScreens.ChatLanding, { shouldAutoFocusCenter = false })
		end
	end, { shouldAutoFocus, setScreenTopBar })

	local onChanged = React.useCallback(function(filterText: string)
		setScreenTopBar(EnumScreens.ChatLanding, { filterText = filterText })
	end, { setScreenTopBar })

	local callback = React.useCallback(function()
		setScreenTopBar(EnumScreens.ChatLanding, { shouldRenderCenter = false, filterText = "" })
	end, { setScreenTopBar })

	local callback2 = React.useCallback(function()
		telemetry.emit(ChatLandingTelemetryEvents.ChatLandingSearchBtnClicked, {})
	end, { telemetry })

	return React.createElement(SearchRow, {
		text = text,
		placeholder = localization.placeholder,
		onChanged = onChanged,
		onExit = if hasExit then callback else nil,
		exitVariant = props.exitVariant,
		cancelText = localization.cancelText,
		shouldAutoFocus = shouldAutoFocus,
		onFocusGained = if reportFocusAsSearchEntry then callback2 else nil,
		height = props.height,
		paddingHorizontal = props.paddingHorizontal,
		LayoutOrder = props.LayoutOrder,
		testId = props.testId or "ChatSearchField",
		exitTestId = "ChatLandingSearch",
	})
end

return ChatLandingSearchRow