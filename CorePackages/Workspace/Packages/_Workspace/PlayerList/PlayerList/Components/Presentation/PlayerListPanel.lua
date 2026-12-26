local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local SignalsReact = require(parent.SignalsReact)
local Foundation = require(parent.Foundation)
local ReactOtter = require(parent.ReactOtter)
local CoreScriptsRoactCommon = require(parent.CoreScriptsRoactCommon)
local createSignalMap = CoreScriptsRoactCommon.Utilities.createSignalMap
local LeaderboardStore = require(parent.LeaderboardStore)

local View = Foundation.View
local ScrollView = Foundation.ScrollView
local useTokens = Foundation.Hooks.useTokens

local PanelContentHeightStore = require(Package.Common.PanelContentHeightStore)
local useReportPanelContentHeight = require(Package.Hooks.useReportPanelContentHeight)
local usePreferredBackgroundStyle = require(Package.Hooks.usePreferredBackgroundStyle)

local useLeaderboardStore = require(Package.Hooks.useLeaderboardStore)
local usePanelLayout = require(Package.Hooks.usePanelLayout)
local usePlatformLeaderboard = require(Package.Hooks.usePlatformLeaderboard)
local useSlideOpenCloseAnimation = require(Package.Hooks.useSlideOpenCloseAnimation)
local useSlideOpenCloseAnimation2 = useSlideOpenCloseAnimation.useSlideOpenCloseAnimation
local PANEL_SLIDE_CONFIG = useSlideOpenCloseAnimation.PANEL_SLIDE_CONFIG
local PANEL_ZOOM_CONFIG = useSlideOpenCloseAnimation.PANEL_ZOOM_CONFIG
local MOBILE_ZOOM_SPRING = useSlideOpenCloseAnimation.MOBILE_ZOOM_SPRING
local MENU_ZOOM_CLOSED_SCALE = useSlideOpenCloseAnimation.MENU_ZOOM_CLOSED_SCALE
local PANEL_RECESS_SCALE = useSlideOpenCloseAnimation.PANEL_RECESS_SCALE
local PANEL_RECESS_TRANSPARENCY = useSlideOpenCloseAnimation.PANEL_RECESS_TRANSPARENCY
local computeStatColumns = require(Package.Common.computeStatColumns)
local PlayerListVisibilityStore = require(Package.Common.PlayerListVisibilityStore)
local PlayerContextualMenuStore = require(Package.Common.PlayerContextualMenuStore)
local toggleContextMenu = PlayerContextualMenuStore.toggleContextMenu
local Constants = require(Package.Common.Constants)

local PanelHeader = require(Package.Components.Presentation.PanelHeader)
local ColumnHeaderRow = require(Package.Components.Presentation.ColumnHeaderRow)
local TeamListView = require(Package.Components.Presentation.TeamListView)
local ConsoleFocusScrollView = require(Package.Components.Presentation.ConsoleFocusScrollView)
local EntryView = require(Package.Components.Presentation.EntryView)
local TabbedLeaderboardBody = require(Package.Components.Presentation.TabbedLeaderboardBody)

local FFlagPlayerListReskin = require(Package.Flags.FFlagPlayerListReskin)

local FallbackSignals = require(Package.Common.FallbackSignals)

local signalMap = createSignalMap()
local signalMap2 = createSignalMap()

local function wrapWithSlide(panelContent, position, xOffset: number, yOffset: number)
	if position == nil then
		return panelContent
	end

	return React.createElement(View, {
		Size = UDim2.fromOffset(xOffset, yOffset),
	}, {
		SlideOffset = React.createElement(View, {
			tag = "size-full",
			Position = position,
		}, { PanelContent = panelContent }),
	})
end

local function createZoomDecorations(scale, transparency, tokens)
	if scale == nil then
		return nil
	end
	local v = {
		UIScale = React.createElement("UIScale", { Scale = scale }),
	}
	if transparency ~= nil then
		v.UIStroke = React.createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = tokens.Color.Stroke.Default.Color3,
			Transparency = transparency,
			Thickness = tokens.Stroke.Standard,
		})
	end
	return v
end

local function renderWithSlideAndZoomDecorations(
	p,
	props,
	p2,
	slidePosition,
	panelWidth: number,
	panelHeight: number,
	zoomDecorations
)
	local children
	if zoomDecorations ~= nil then
		children = Cryo.Dictionary.join(p2, zoomDecorations)
	else
		children = p2
	end

	return wrapWithSlide(
		React.createElement(p, props, children),
		slidePosition,
		panelWidth,
		panelHeight
	)
end

local function PlayerListPanelContent(props)
	-- never runs, left out: pairs(..), tostring(..), :format(..), .teamEntry = .., .isNeutral = .., .hasNonNeutralTeams = .. and 7 more
	local isSmallTouchDevice = props.isSmallTouchDevice == true
	local title = props.title
	local platformLeaderboardOverride = props.platformLeaderboardOverride
	local leaderboardStore = useLeaderboardStore()
	local localPlayerOverride = props.localPlayerOverride or game:GetService("Players").LocalPlayer

	local v = if leaderboardStore then leaderboardStore.getTeamList() else signalMap

	local v2 = if leaderboardStore then leaderboardStore.getGameStatsList() else signalMap2

	local allTeams = SignalsReact.useSignalState(v.getAllData)
	local signalState = SignalsReact.useSignalState(v2.getAllData)
	local count = v2.getCount(false)

	local v3 = if FFlagPlayerListReskin then platformLeaderboardOverride or usePlatformLeaderboard() else nil

	local getHasActiveLeaderboard
	if v3 then
		getHasActiveLeaderboard = v3.getHasActiveLeaderboard
	else
		getHasActiveLeaderboard = FallbackSignals.getHasActiveLeaderboard
	end

	local signalState2 = if FFlagPlayerListReskin then SignalsReact.useSignalState(getHasActiveLeaderboard) else false

	local panelLayout = usePanelLayout(isSmallTouchDevice, count, signalState2)

	local tokens = useTokens()
	local backgroundStyle = usePreferredBackgroundStyle(tokens.Color.OverMedia.OverMedia_200)

	local signalState3 = SignalsReact.useSignalState(PlayerListVisibilityStore.getEffectiveVisible)

	local onClose = React.useCallback(function()
		if not PlayerListVisibilityStore.getEffectiveVisible(false) then
			return
		end

		PlayerContextualMenuStore.closeContextMenu()
		PlayerListVisibilityStore.setVisible(false)
	end, {})

	local onActivated = if signalState3 then toggleContextMenu else nil
	local signalState4 = SignalsReact.useSignalState(PlayerContextualMenuStore.getMenuData)
	local flag = signalState4 ~= nil
	local animatedBinding, fn = ReactOtter.useAnimatedBinding(0)

	React.useEffect(function()
		if not isSmallTouchDevice then
			return
		end
		fn(ReactOtter.spring(if flag then 1 else 0, MOBILE_ZOOM_SPRING))
	end, { flag, isSmallTouchDevice })
	local openCloseOffset = props.openCloseOffset
	local v4 = isSmallTouchDevice and openCloseOffset ~= nil
	local scale = React.useMemo(function()
		if not v4 or openCloseOffset == nil then
			return nil
		end
		return React.joinBindings({ openCloseOffset, animatedBinding }):map(function(list)
			local item = list[1]
			local item2 = list[2]
			local v = 1 + (MENU_ZOOM_CLOSED_SCALE - 1) * item
			local remaining = 1 - (1 - PANEL_RECESS_SCALE) * item2
			return v * remaining
		end)
	end, { v4, openCloseOffset, animatedBinding })
	local groupTransparency = React.useMemo(function()
		if not v4 or openCloseOffset == nil then
			return nil
		end
		return React.joinBindings({ openCloseOffset, animatedBinding }):map(function(list)
			local item = list[1]
			local item2 = list[2]
			return 1 - (1 - item) * (1 - PANEL_RECESS_TRANSPARENCY * item2)
		end)
	end, { v4, openCloseOffset, animatedBinding })

	local transparency = React.useMemo(function()
		if groupTransparency == nil then
			return nil
		end
		local transparency = tokens.Color.Stroke.Default.Transparency
		return groupTransparency:map(function(value: number)
			return transparency + (1 - transparency) * value
		end)
	end, { groupTransparency, tokens.Color.Stroke.Default.Transparency })
	local zoomDecorations = createZoomDecorations(scale, transparency, tokens)

	local scrollingFrameRef = useReportPanelContentHeight(panelLayout.columnHeaderHeight)

	React.useEffect(function()
		return function()
			PanelContentHeightStore.reset()
		end
	end, {})

	local flag2 = false
	if isSmallTouchDevice and localPlayerOverride ~= nil and leaderboardStore ~= nil then
		local count2 = v.getCount(false)
		flag2 = count2 > 0 or count > 0
	end

	local maxStatColumns = panelLayout.maxStatColumns

	local statColumns = React.useMemo(function()
		return computeStatColumns(v2, maxStatColumns)
	end, { signalState, v2, maxStatColumns })

	local hasNonNeutralTeams = false
	if leaderboardStore then
		for k, allTeam in pairs(allTeams) do
			if allTeam and k ~= "Neutral" then
				hasNonNeutralTeams = true
				break
			end
		end
	end

	local scrollViewProps = {
		LayoutOrder = 2,
		tag = "fill size-full-0",
		layout = {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
		},
		scroll = {
			AutomaticCanvasSize = nil,

			ScrollingDirection = Enum.ScrollingDirection.Y,
		},
		scrollingFrameRef = scrollingFrameRef,
		selectionGroup = Constants.CONSOLE_FOCUS_SCROLL_ESCAPE_UP,
		selection = Constants.NOT_SELECTABLE,
	}

	local playerRows
	if leaderboardStore then
		playerRows = React.createElement(ConsoleFocusScrollView, {
			allTeams = allTeams,
			hasNonNeutralTeams = hasNonNeutralTeams,
			leaderboardStore = leaderboardStore,
			statColumns = statColumns,
			statWidth = panelLayout.statWidth,
			rowHeight = panelLayout.rowHeight,
			columnHeaderHeight = panelLayout.columnHeaderHeight,
			localPlayer = localPlayerOverride,
			scrollViewProps = scrollViewProps,
			onActivated = onActivated,
		})
	else
		playerRows = React.createElement(ScrollView, scrollViewProps, {})
	end

	local children = {
		StickySelfRow = if flag2
			then React.createElement(EntryView, {
				player = localPlayerOverride,
				leaderboardStore = leaderboardStore,
				statColumns = statColumns,
				statWidth = panelLayout.statWidth,
				rowHeight = panelLayout.rowHeight,
				onActivated = onActivated,
				isCurrentUser = true,
				layoutOrder = 0,
			})
			else nil,

		ColumnHeaders = React.createElement(ColumnHeaderRow, {
			statColumns = statColumns,
			statWidth = panelLayout.statWidth,
			headerHeight = panelLayout.columnHeaderHeight,
			layoutOrder = 1,
		}),

		PlayerRows = playerRows,
	}

	local strokestandardstrokedefault = transparency == nil
	local panelProps = React.useMemo(
		function()
			return {
				Size = UDim2.fromOffset(panelLayout.panelWidth, panelLayout.panelHeight),
				tag = {
					["col radius-medium"] = true,
					["stroke-standard stroke-default"] = strokestandardstrokedefault,
				},
				backgroundStyle = backgroundStyle,
				Visible = true,
				GroupTransparency = groupTransparency,
				selectionGroup = Constants.CONSOLE_FOCUS_ISOLATE,
				selection = Constants.NOT_SELECTABLE,
			}
		end,
		{
			panelLayout.panelWidth,
			panelLayout.panelHeight,
			strokestandardstrokedefault,
			backgroundStyle,
			groupTransparency,
		}
	)

	local element = React.createElement(PanelHeader, {
		onClose = onClose,
		isDisabled = not signalState3,
		height = panelLayout.headerHeight,
		title = title,
		layoutOrder = 1,
	})

	local element2 = React.createElement(Foundation.Divider, { LayoutOrder = 2 })

	if FFlagPlayerListReskin then
		local serverBody = React.createElement(
			View,
			{ LayoutOrder = 4, tag = "col fill size-full-0" },
			children
		)
		return renderWithSlideAndZoomDecorations(TabbedLeaderboardBody, {
			serverBody = serverBody,
			panelHeader = element,
			panelDivider = element2,
			panelProps = panelProps,
		}, {}, props.slidePosition, panelLayout.panelWidth, panelLayout.panelHeight, zoomDecorations)
	end

	return renderWithSlideAndZoomDecorations(View, panelProps, {
		Header = element,
		HeaderDivider = element2,
		LeaderboardBody = React.createElement(
			View,
			{ LayoutOrder = 3, tag = "col fill size-full-0" },
			children
		),
	}, props.slidePosition, panelLayout.panelWidth, panelLayout.panelHeight, zoomDecorations)
end

local function PlayerListPanel(props)
	local signalState = SignalsReact.useSignalState(PlayerListVisibilityStore.getEffectiveVisible)
	local isSmallTouchDevice = props.isSmallTouchDevice == true

	local slideOpenCloseAnimation = useSlideOpenCloseAnimation2(
		signalState,
		if isSmallTouchDevice then PANEL_ZOOM_CONFIG else PANEL_SLIDE_CONFIG
	)
	if not slideOpenCloseAnimation.shouldMount then
		return nil
	end
	return React.createElement(PlayerListPanelContent, {
		isSmallTouchDevice = props.isSmallTouchDevice,
		title = props.title,
		localPlayerOverride = props.localPlayerOverride,
		platformLeaderboardOverride = props.platformLeaderboardOverride,
		slidePosition = if isSmallTouchDevice then nil else slideOpenCloseAnimation.position,
		openCloseOffset = if isSmallTouchDevice then slideOpenCloseAnimation.offset else nil,
	})
end

return React.memo(PlayerListPanel)