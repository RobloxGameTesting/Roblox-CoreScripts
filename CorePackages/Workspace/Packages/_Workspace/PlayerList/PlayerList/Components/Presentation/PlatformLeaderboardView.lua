local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local Players = game:GetService("Players")

local React = require(parent.React)
local CoreGuiCommon = require(parent.CoreGuiCommon)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local Foundation = require(parent.Foundation)

local View = Foundation.View
local Text = Foundation.Text
local ScrollView = Foundation.ScrollView
local useTokens = Foundation.Hooks.useTokens

local Constants = require(Package.Common.Constants)
local useGamepadStickScroll = CoreGuiCommon.Hooks.useGamepadStickScroll
local useReportPanelContentHeight = require(Package.Hooks.useReportPanelContentHeight)
local usePlatformLeaderboard = require(Package.Hooks.usePlatformLeaderboard)
local PlatformEntryView = require(Package.Components.Presentation.PlatformEntryView)
local EmptyAndErrorStates = require(Package.Components.Presentation.EmptyAndErrorStates)
local resolveDisplayName = require(Package.Common.resolveDisplayName)
local getPeopleHeaderLabel = require(Package.Common.getPeopleHeaderLabel)
local FFlagPlayerListLocalizeGameText = require(Package.Flags.FFlagPlayerListLocalizeGameText)
local FFlagPlayerListReskin = require(Package.Flags.FFlagPlayerListReskin)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local LoadingState = EmptyAndErrorStates.LoadingState
local EmptyFriendsState = EmptyAndErrorStates.EmptyFriendsState
local ServiceUnavailableState = EmptyAndErrorStates.ServiceUnavailableState

local LeaderboardViewChangeTelemetry
local function getLeaderboardViewChangeTelemetry() -- 2 equivalent calls inferred from this helper
	if LeaderboardViewChangeTelemetry == nil then
		LeaderboardViewChangeTelemetry = require(Package.Common.LeaderboardViewChangeTelemetry)
	end
	return LeaderboardViewChangeTelemetry
end

local signal = Signals.createSignal(nil)
local signal2 = Signals.createSignal(nil)
local signalMap = require(parent.CoreScriptsRoactCommon).Utilities.createSignalMap()

local function formatRelativeTimeLegacy(lastRefreshedAt: number?, now: number): string -- 1 equivalent call inferred from this helper
	if lastRefreshedAt == nil then
		return "Unable to load"
	end
	local progress = math.max(0, math.floor((now - lastRefreshedAt) / 60))
	return `Last updated {progress} min ago`
end

local function PlatformLeaderboardViewImpl(props)
	local tab = props.tab
	local isFriends = tab == "Friends"
	local useLegacyPanelStyling = props.legacyPanelBackgroundColor ~= nil
	local platformLeaderboard = usePlatformLeaderboard()

	local tokens = useTokens()
	local scale = tokens.Config.UI.Scale
	local rowHeight = Constants.PLATFORM_ROW_HEIGHT * scale
	local rowHeight2 = Constants.PLATFORM_HEADER_HEIGHT * scale
	local yOffset = Constants.PLATFORM_FOOTER_HEIGHT * scale
	local rankWidth = Constants.PLATFORM_RANK_WIDTH * scale
	local scoreWidth = Constants.PLATFORM_SCORE_WIDTH * scale

	local reportPanelContentHeight = useReportPanelContentHeight(rowHeight2 + rowHeight + yOffset)
	local ref = React.useRef(nil)
	local callback = React.useCallback(function(current)
		ref.current = current
		reportPanelContentHeight(current)
	end, { reportPanelContentHeight })

	useGamepadStickScroll({
		actionName = "RbxPlayerListReskinGamepadStickScroll",
		scrollingFrameRef = ref,
		enabled = not useLegacyPanelStyling,
	})

	local v
	if platformLeaderboard then
		v = if isFriends then platformLeaderboard.friendsEntries else platformLeaderboard.globalEntries
	else
		v = signalMap
	end

	local fn = if platformLeaderboard
		then (if isFriends then platformLeaderboard.getFriendsLastRefreshedAt else platformLeaderboard.getGlobalLastRefreshedAt)
		else signal

	local scoreGetter
	if platformLeaderboard then
		scoreGetter = if isFriends then platformLeaderboard.getUserFriendScore else platformLeaderboard.getUserScore
	else
		scoreGetter = signal
	end

	local rankGetter
	if platformLeaderboard then
		rankGetter = if isFriends then platformLeaderboard.getUserFriendRank else platformLeaderboard.getUserRank
	else
		rankGetter = signal
	end

	local v2 = if platformLeaderboard then platformLeaderboard.getUnit else signal2

	local state, setState = React.useState("loading")
	local state2, setState2 = React.useState(0)
	local ref2 = React.useRef(false)

	local signalState = SignalsReact.useSignalState(v.getAllData)

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return fn(p) ~= nil
		end)
	end, { fn })
	local signalState2 = SignalsReact.useSignalState(computed)

	local count = 0
	for _ in pairs(signalState) do
		count += 1
	end

	local rankHeader
	local text

	if FFlagPlayerListLocalizeGameText then
		local signalState3 = SignalsReact.useSignalState(fn)

		local _, setState3 = React.useState(0)
		React.useEffect(function()
			local thread
			local function schedule() -- 1 equivalent call inferred from this helper
				thread = task.delay(300, function()
					setState3(function(x)
						return x + 1
					end)
					schedule()
				end)
			end
			schedule() -- inferred equivalent call
			return function()
				if thread then
					task.cancel(thread)
					thread = nil
				end
			end
		end, {})

		local minutes
		if signalState3 == nil then
			minutes = 0
		else
			minutes = math.max(0, math.floor((os.time() - signalState3) / 60))
		end
		local localization = useLocalization({
			rankHeader = "InGame.PlayerList.RankHeader",
			footerUnableToLoad = "InGame.PlayerList.FooterUnableToLoad",
			footerLastUpdated = { "InGame.PlayerList.FooterLastUpdated", minutes = minutes },
		})
		rankHeader = localization.rankHeader
		text = if signalState3 == nil then localization.footerUnableToLoad else localization.footerLastUpdated
	else
		local lastRefreshedAt = SignalsReact.useSignalBinding(fn)

		local tick, setTick = React.useBinding(os.time())
		React.useEffect(function()
			local thread
			local function schedule() -- 1 equivalent call inferred from this helper
				thread = task.delay(300, function()
					setTick(os.time())
					schedule()
				end)
			end
			schedule() -- inferred equivalent call
			return function()
				if thread then
					task.cancel(thread)
					thread = nil
				end
			end
		end, {})
		text = React.useMemo(function()
			return React.joinBindings({
				lastRefreshedAt = lastRefreshedAt,
				tick = tick,
			}):map(function(value)
				return formatRelativeTimeLegacy(value.lastRefreshedAt, os.time()) -- inferred equivalent call
			end)
		end, { lastRefreshedAt, tick })
	end

	React.useEffect(function()
		if platformLeaderboard then
			platformLeaderboard:fireTabOpened(tab)
		end
		return function()
			if platformLeaderboard then
				platformLeaderboard:fireTabClosed(tab)
			end
		end
	end, { platformLeaderboard, tab })

	React.useEffect(function()
		ref2.current = false
		setState("loading")
		if signalState2 then
			return function()
				ref2.current = true
			end
		end
		local thread = task.delay(30, function()
			if not ref2.current then
				setState("error")
			end
		end)
		return function()
			ref2.current = true
			task.cancel(thread)
		end
	end, { platformLeaderboard, tab, signalState2, state2 })

	if FFlagPlayerListReskin then
		React.useEffect(function()
			if useLegacyPanelStyling or state ~= "error" then
				return
			end
			getLeaderboardViewChangeTelemetry().logLoadError(string.lower(tab)) -- inferred equivalent call
		end, { state, useLegacyPanelStyling })
	end

	local localPlayer = Players.LocalPlayer
	local displayName = React.useMemo(function()
		return if localPlayer then resolveDisplayName(localPlayer) else nil
	end, { localPlayer })

	local scoreLabel = SignalsReact.useSignalState(v2)

	local peopleHeaderLabel = getPeopleHeaderLabel()

	local onRetry = React.useCallback(function()
		if FFlagPlayerListReskin and not useLegacyPanelStyling then
			getLeaderboardViewChangeTelemetry().logRetryError(string.lower(tab)) -- inferred equivalent call
		end
		if platformLeaderboard then
			platformLeaderboard:fireTabClosed(tab)
			platformLeaderboard:fireTabOpened(tab)
		end
		setState("loading")
		setState2(function(x)
			return x + 1
		end)
	end, { platformLeaderboard, tab, useLegacyPanelStyling })

	if platformLeaderboard == nil or not signalState2 then
		if state == "error" then
			return React.createElement(ServiceUnavailableState, {
				onRetry = onRetry,
				layoutOrder = props.layoutOrder,
				useLegacyPanelStyling = useLegacyPanelStyling,
			})
		end
		return React.createElement(LoadingState, {
			layoutOrder = props.layoutOrder,
			useLegacyPanelStyling = useLegacyPanelStyling,
		})
	end

	if isFriends and count == 0 then
		return React.createElement(EmptyFriendsState, {
			layoutOrder = props.layoutOrder,
			useLegacyPanelStyling = useLegacyPanelStyling,
		})
	end

	local children = {}
	for k, state3 in pairs(signalState) do
		children[`Row_{k}`] = React.createElement(PlatformEntryView, {
			scoreGetter = state3.getScore,
			rankGetter = state3.getRank,
			displayName = state3.displayName,
			isViewer = false,
			showDivider = true,
			rowHeight = rowHeight,
			rankWidth = rankWidth,
			scoreWidth = scoreWidth,
		})
	end

	local rows = React.createElement(ScrollView, {
		tag = "fill size-full-0",
		layout = {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			SortOrder = Enum.SortOrder.LayoutOrder,
		},
		scroll = {
			AutomaticCanvasSize = if useLegacyPanelStyling then Enum.AutomaticSize.Y else nil,
			ScrollingDirection = Enum.ScrollingDirection.Y,
		},
		scrollingFrameRef = if not useLegacyPanelStyling then callback else nil,
		selection = Constants.NOT_SELECTABLE,
	}, children)

	local columnHeader
	if useLegacyPanelStyling then
		columnHeader = React.createElement("Frame", {
			Name = "LegacyPlatformColumnHeader",
			Size = UDim2.new(1, 0, 0, rowHeight2),
			LayoutOrder = 1,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, {
			Header = React.createElement(PlatformEntryView, {
				isHeader = true,
				scoreLabel = scoreLabel,
				peopleHeaderText = peopleHeaderLabel,
				rankHeaderText = rankHeader,
				rowHeight = rowHeight2,
				rankWidth = rankWidth,
				scoreWidth = scoreWidth,
			}),
		})
	else
		columnHeader = React.createElement(View, {
			tag = "size-full-0 bg-surface-100",
			Size = UDim2.new(1, 0, 0, rowHeight2),
			LayoutOrder = 1,
		}, {
			Header = React.createElement(PlatformEntryView, {
				isHeader = true,
				scoreLabel = scoreLabel,
				peopleHeaderText = peopleHeaderLabel,
				rankHeaderText = rankHeader,
				rowHeight = rowHeight2,
				rankWidth = rankWidth,
				scoreWidth = scoreWidth,
			}),
		})
	end

	local footer
	if useLegacyPanelStyling then
		footer = React.createElement("Frame", {
			Name = "LegacyPlatformFooter",
			Size = UDim2.new(1, 0, 0, yOffset),
			LayoutOrder = 6,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, {
			FooterInner = React.createElement(View, {
				tag = "row align-x-right align-y-center size-full padding-x-medium padding-y-xsmall",
				Size = UDim2.fromScale(1, 1),
			}, {
				FooterText = React.createElement(Text, {
					Text = text,
					tag = "auto-xy text-caption-small text-align-x-right content-muted",
				}),
			}),
		})
	else
		footer = React.createElement(View, {
			tag = "row align-x-right align-y-center size-full-0 padding-x-medium padding-y-xsmall stroke-standard stroke-default bg-surface-100",
			Size = UDim2.new(1, 0, 0, yOffset),
			LayoutOrder = 6,
		}, {
			FooterText = React.createElement(Text, {
				Text = text,
				tag = "auto-xy text-caption-small text-align-x-right content-muted",
			}),
		})
	end

	return React.createElement(View, {
		tag = "col fill size-full-0",
		LayoutOrder = props.layoutOrder,
	}, {
		ColumnHeader = columnHeader,
		PinnedViewer = React.createElement(PlatformEntryView, {
			scoreGetter = scoreGetter,
			rankGetter = rankGetter,
			displayName = displayName,
			isViewer = true,
			highlightViewerRow = not useLegacyPanelStyling,
			layoutOrder = 3,
			rowHeight = rowHeight,
			rankWidth = rankWidth,
			scoreWidth = scoreWidth,
		}),

		RowList = React.createElement(
			View,
			{ tag = "col fill size-full-0", LayoutOrder = 5 },
			{ Rows = rows }
		),

		Footer = footer,
	})
end

return React.memo(PlatformLeaderboardViewImpl)