local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local LocalizationService = game:GetService("LocalizationService")
local AppComposition = require(parent.AppComposition)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local MomentsCommon = require(parent.MomentsCommon)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local SignalsReact = require(parent.SignalsReact)
local useEventCallback = require(parent.ReactUtils).useEventCallback
local MomentSearchBackHandler = require(script.Parent.MomentSearchBackHandler)
local MomentSearchProvider = require(script.Parent.MomentSearchProvider)
local MomentSearchView = require(script.Parent.MomentSearchView)
local MomentSearchTileView = require(script.Parent.MomentSearchTileView)
local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local createSnapshotFeedSource = require(Moments.Components.Feed.Sources.createSnapshotFeedSource)
local toMediaItem = require(Moments.Components.Feed.Media.toMediaItem)
local FFlagMomentsContextualMenuFocusNavigation = require(Moments.Flags.FFlagMomentsContextualMenuFocusNavigation)
local FFlagMomentsSearchInterface = require(Moments.Flags.FFlagMomentsSearchInterface)

local getCommentsSheetStore =
	if FFlagMomentsSearchInterface then require(Moments.Components.Comments.Sheet.getCommentsSheetStore) else nil

local useSignalState = SignalsReact.useSignalState
local GetMomentsCapabilities = MomentsCommon.Stores.GetMomentsCapabilities
local fireAnalyticsEvent = MomentsCommon.Analytics.fireAnalyticsEvent
local reportMomentsSearchAction = MomentsCommon.Analytics.reportMomentsSearchAction
local reportMomentsSearchResults = MomentsCommon.Analytics.reportMomentsSearchResults
local reportMomentsSearchLatency = MomentsCommon.Analytics.reportMomentsSearchLatency
local EventNames = MomentsCommon.Analytics.EventNames
local FormFactor = MomentsCommon.Enums.FormFactor
local useFormFactor = MomentsCommon.Hooks.useFormFactor
local useCompositionLayout = AppComposition.useCompositionLayout

local options = {
	search = "Feature.Moments.Label.Search",
	empty = "CommonUI.Controls.NoResultsFound",
	error = "Feature.Moments.Label.Error",
	retry = "Feature.Moments.Action.TryAgain",
	more = "Feature.Moments.Action.LoadMore",
	cancel = "Feature.Moments.Action.Cancel",
	recommended = "Feature.Moments.Label.FeedRecommended",
}

local function initialState() -- 3 equivalent calls inferred from this helper
	return { query = "", ids = {}, cursor = nil, status = "idle" }
end

local function useMomentSearchViewModel(data)
	local tokens = Foundation.Hooks.useTokens()
	local localization = Localization.Hooks.useLocalization(options)
	local localizationRoact = React.useContext(Localization.LocalizationRoactContext)
	local recommended = localization.recommended
	if localizationRoact ~= nil then
		local success, result = pcall(function()
			return localizationRoact:Format("Feature.Moments.Label.RecommendedMoments")
		end)
		if
			success
			and typeof(result) == "string"
			and result ~= ""
			and result ~= "Feature.Moments.Label.RecommendedMoments"
		then
			recommended = result
		end
	end
	local deviceInsets = MomentsCommon.Hooks.useDeviceInsets()
	local statusBarHeight = MomentsCommon.Hooks.useStatusBarHeight()
	local formFactor = useFormFactor()

	local margin = 0
	if FFlagMomentsSearchInterface then
		margin = useCompositionLayout().margin
	end
	local momentsCapabilities = GetMomentsCapabilities(false)
	local signalState = useSignalState(momentsCapabilities.getIsInfiniteScrollEnabled)
	local signalState2 = useSignalState(momentsCapabilities.getMaxMomentsBeforeEndState)
	local signalState3 = useSignalState(momentsCapabilities.getIsEngagementMetricsEnabled)
	local state, setState = React.useState(initialState)

	local state2, setState2 = React.useState(false)
	local presentation = formFactor == FormFactor.Wide and state.status == "idle" and not state2 and "popover"
		or "compact"

	local ref = React.useRef(state)
	local ref2 = React.useRef(0)
	local ref3 = React.useRef(true)
	local text, setText = React.useState("")
	local ref4 = React.useRef("")
	local state3, setState3 = React.useState(0)
	local state4, setState4 = React.useState(nil)

	local ids, setIds = React.useState({})
	local ref5 = React.useRef(nil)
	local ref6 = React.useRef(nil)
	local ref7 = React.useRef(nil)
	local ref8 = React.useRef(false)

	local function update(current) -- 6 equivalent calls inferred from this helper
		ref.current = current
		setState(current)
	end

	local function logSearchEvent(p, p2) -- 8 equivalent calls inferred from this helper
		if not FFlagMomentsSearchInterface then
			return
		end
		local current = ref7.current
		if current == nil then
			return
		end
		p2.searchSessionId = current
		fireAnalyticsEvent(p, p2)
	end

	React.useEffect(function()
		ref3.current = true
		if FFlagMomentsSearchInterface then
			ref7.current = game:GetService("HttpService"):GenerateGUID(false)
			ref8.current = false
			logSearchEvent(EventNames.SearchOpened, {}) -- inferred equivalent call
			reportMomentsSearchAction("opened")
		end
		if data.autoFocus ~= false and ref5.current then
			ref5.current.focus()
		end
		return function()
			ref3.current = false
			ref2.current += 1
			if ref5.current then
				ref5.current.releaseFocus()
			end
		end
	end, { data.autoFocus })

	React.useEffect(function()
		local flag = false
		task.spawn(function()
			local success, result = pcall(data.provider.fetchRecommendationsAsync)
			if flag or not ref3.current then
				return
			end
			if not success or typeof(result) ~= "table" or typeof(result.momentIds) ~= "table" then
				return
			end
			setIds(result.momentIds)
		end)
		return function()
			flag = true
		end
	end, { data.provider })

	local function request(query: string, cursor: string?)
		if ref.current.status == "loading" then
			return
		end
		local current = ref.current
		local refCurrent = ref2.current
		update({ query = query, ids = current.ids, cursor = cursor, status = "loading" }) -- inferred equivalent call
		task.spawn(function()
			local now = if FFlagMomentsSearchInterface and cursor ~= nil then 0 else os.clock()
			local success, result = pcall(data.provider.searchAsync, query, cursor)
			if not ref3.current or ref2.current ~= refCurrent then
				return
			end

			if not success or typeof(result) ~= "table" or typeof(result.momentIds) ~= "table" then
				if FFlagMomentsSearchInterface and cursor == nil then
					logSearchEvent(EventNames.SearchResultsFailed, { -- inferred equivalent call
						hadPreviousResults = tostring(#current.ids > 0),
					})
					reportMomentsSearchResults("failed")
					reportMomentsSearchLatency("failed", math.round((os.clock() - now) * 1000))
				end
				update({ query = query, ids = current.ids, cursor = cursor, status = "error" }) -- inferred equivalent call
				return
			end
			local clone = if result.reset then {} else table.clone(current.ids)
			local len = #clone
			local set = {}
			for _, key in clone do
				set[key] = true
			end
			for _, momentId in result.momentIds do
				if not set[momentId] then
					set[momentId] = true
					table.insert(clone, momentId)
				end
			end

			local nextCursor = result.nextCursor
			if cursor ~= nil and #clone == len and nextCursor == cursor then
				nextCursor = nil
			end
			if FFlagMomentsSearchInterface and cursor == nil then
				local status = #clone == 0 and "empty" or "ready"
				logSearchEvent(EventNames.SearchResultsReady, { -- inferred equivalent call
					resultCount = tostring(#clone),
					hasMore = tostring(nextCursor ~= nil),
					status = status,
				})
				reportMomentsSearchResults(status)
				reportMomentsSearchLatency(status, math.round((os.clock() - now) * 1000))
			end
			update({ query = query, ids = clone, cursor = nextCursor, status = "ready" }) -- inferred equivalent call
		end)
	end

	local function submit(current: string)
		ref2.current += 1
		ref4.current = current
		setText(current)
		update(initialState()) -- inferred equivalent call
		if ref5.current then
			ref5.current.releaseFocus()
		end
		if ref6.current then
			ref6.current.CanvasPosition = Vector2.zero
		end
		local query = current:match("^%s*(.-)%s*$") or ""
		if query ~= "" then
			setState2(true)
			if FFlagMomentsSearchInterface then
				ref8.current = true
				logSearchEvent(EventNames.SearchSubmitted, { queryLength = tostring(#query) }) -- inferred equivalent call
				reportMomentsSearchAction("submitted")
			end
			request(query, nil)
		end
	end

	local function clearToLanding()
		ref2.current += 1
		ref4.current = ""
		setText("")
		setState4(nil)
		setState2(false)
		update(initialState()) -- inferred equivalent call
		if ref5.current then
			ref5.current.releaseFocus()
		end
		if ref6.current then
			ref6.current.CanvasPosition = Vector2.zero
		end
	end

	local function onChanged(current: string)
		if current == ref4.current then
			return
		end

		if FFlagMomentsSearchInterface and current:match("^%s*$") ~= nil and ref4.current:match("^%s*$") == nil then
			clearToLanding()
			return
		end
		ref2.current += 1
		ref4.current = current
		setText(current)
		update(initialState()) -- inferred equivalent call
	end

	local function onMore() -- 2 equivalent calls inferred from this helper
		local current = ref.current
		if current.status == "ready" and current.cursor ~= nil then
			request(current.query, current.cursor)
		end
	end

	local function isNearBottom(scrollingFrame): boolean -- 2 equivalent calls inferred from this helper
		return scrollingFrame.CanvasPosition.Y + scrollingFrame.AbsoluteWindowSize.Y >= scrollingFrame.AbsoluteCanvasSize.Y - 200
	end

	local function onLayoutOrScrollChanged(scrollingFrame)
		if signalState and isNearBottom(scrollingFrame) then -- inferred equivalent call
			onMore() -- inferred equivalent call
		end
	end

	if FFlagMomentsSearchInterface then
		React.useEffect(function()
			if not signalState or state.status ~= "ready" or state.cursor == nil then
				return
			end
			local flag = false
			task.defer(function()
				if flag or not ref3.current then
					return
				end
				local current = ref6.current
				if current ~= nil and ref.current.status == "ready" and isNearBottom(current) then -- inferred equivalent call
					onMore() -- inferred equivalent call
				end
			end)
			return function()
				flag = true
			end
		end, { state.status, #state.ids, state.cursor, signalState })
	end

	local function makeTiles(ids, flag: boolean, kind: string?)
		local tiles = {}
		for itemPosition, id in ids do
			local moment = data.provider.getMoment(id)
			if moment == nil then
				continue
			end
			local mediaItem = toMediaItem({ kind = "moment", moment = moment })
			if mediaItem == nil then
				continue
			end
			local reactionCount = if flag then data.provider.getReactionCount(id) else nil
			table.insert(tiles, {
				id = id,
				mediaItem = mediaItem,
				title = moment.metadata.experienceName or "",
				universeId = moment.metadata.universeId,
				reactionText = if reactionCount ~= nil
					then Localization.abbreviateCount(reactionCount, LocalizationService.RobloxLocaleId)
					else nil,

				onActivated = function()
					if ref5.current then
						ref5.current.releaseFocus()
					end

					local moment = data.provider.getMoment(id)
					if moment == nil then
						return
					end
					if FFlagMomentsSearchInterface and kind ~= nil then
						local feedItemId = moment.recommendationMetadata.feedItemId
						local state = {
							momentId = id,
							itemPosition = tostring(itemPosition),
						}
						if feedItemId ~= nil and feedItemId ~= "" then
							state.feedItemId = feedItemId
						end
						if kind == "result" then
							state.queryLength = tostring(#ref.current.query)
							logSearchEvent(EventNames.SearchResultPressed, state) -- inferred equivalent call
							reportMomentsSearchAction("result_pressed")
						else
							logSearchEvent(EventNames.SearchRecommendationPressed, state) -- inferred equivalent call
							reportMomentsSearchAction("recommendation_pressed")
						end
					end
					setState4({ ids = table.clone(ids), id = id })
				end,
			})
		end
		return tiles
	end

	local result = React.useMemo(function()
		if state4 == nil then
			return nil
		end
		local list = {}
		local index
		for _, id in state4.ids do
			local moment = data.provider.getMoment(id)
			if moment then
				table.insert(list, { kind = "moment", moment = moment })
				if id == state4.id then
					index = #list
				end
			end
		end
		if index == nil then
			return nil
		end

		if not signalState then
			local clampedSignalState = math.max(1, signalState2)
			local clamped = math.clamp(
				index - math.floor((clampedSignalState - 1) / 2),
				1,
				math.max(1, #list - clampedSignalState + 1)
			)
			local list2 = {}
			for i = clamped, math.min(#list, clamped + clampedSignalState - 1) do
				table.insert(list2, list[i])
			end
			list = list2
			index -= clamped - 1
		end
		return {
			source = createSnapshotFeedSource(list, {
				recommendationSource = MomentsCommon.Analytics.RecommendationSource.Search,
				id = "search",
			}),
			index = index,
		}
	end, { state4, data.provider, signalState, signalState2 })

	React.useEffect(function()
		if state4 ~= nil and result == nil then
			setState4(nil)
		end
	end, { state4, result, setState4 })

	local function onNavigateBack()
		if state4 ~= nil then
			setState4(nil)
			return
		end
		local flag = ref.current.status == "idle" and ref4.current:match("^%s*$") ~= nil
		if not flag then
			clearToLanding()
			return
		end
		if FFlagMomentsSearchInterface then
			logSearchEvent(EventNames.SearchClosed, { -- inferred equivalent call
				closeReason = "back",
				hadQuery = tostring(ref8.current),
			})
			reportMomentsSearchAction("closed")
		end
		data.onBack()
	end

	local columns = math.clamp(math.floor(state3 / 140), 3, 6)
	local xOffset = math.max(0, (state3 - (columns - 1) * 2) / columns)
	local isFocusable
	if FFlagMomentsContextualMenuFocusNavigation or FFlagMomentsSearchInterface then
		local useRegistryEntry = FocusNavigationUtils.FocusNavigableSurfaceRegistry.useRegistryEntry

		local registryEntry = useRegistryEntry(FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum.ContextualMenu)

		local registryEntry2 = useRegistryEntry(FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum.PopUp)

		local registryEntry3 = useRegistryEntry(FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum.PeekView)
		isFocusable = registryEntry == nil and registryEntry2 == nil and registryEntry3 == nil
	end

	local playbackActive = data.playbackActive ~= false
	if getCommentsSheetStore ~= nil then
		local commentsSheetStore = getCommentsSheetStore(false)

		local eventCallback = useEventCallback(function()
			if isFocusable and not commentsSheetStore.getIsOpen(false) then
				onNavigateBack()
			end
		end)

		React.useEffect(function()
			if not playbackActive then
				return
			end

			local fn = MomentSearchBackHandler.register(eventCallback)

			local inputBeganConnection = game:GetService("UserInputService").InputBegan:Connect(function(
				input,
				gameProcessed
			)
				if not gameProcessed and input.KeyCode == Enum.KeyCode.Escape then
					eventCallback()
				end
			end)
			return function()
				inputBeganConnection:Disconnect()
				fn()
			end
		end, { playbackActive, eventCallback })
	end

	local status = state.status
	local showLanding = state.status == "idle" and text:match("^%s*$") ~= nil
	local tiles = makeTiles(
		ids,
		false,
		FFlagMomentsSearchInterface and "recommendation" or nil
	)
	local tiles2 = makeTiles(state.ids, signalState3, FFlagMomentsSearchInterface and "result" or nil)
	local hasMore = state.cursor ~= nil

	local showLoadMore
	if FFlagMomentsSearchInterface then
		showLoadMore = state.cursor ~= nil and not signalState
	else
		showLoadMore = state.cursor ~= nil
	end

	local udim = UDim2.fromOffset(xOffset, xOffset * 1.5)

	local padding = data.padding
	if not padding then
		if presentation == "popover" then
			padding = {}
		else
			padding = {
				top = UDim.new(0, statusBarHeight),
				left = UDim.new(
					0,
					if FFlagMomentsSearchInterface then math.max(deviceInsets.left, margin) else deviceInsets.left
				),
				right = UDim.new(
					0,
					if FFlagMomentsSearchInterface then math.max(deviceInsets.right, margin) else deviceInsets.right
				),
			}
		end
	end

	local v = {
		text = text,
		onChanged = onChanged,
		onSubmit = function()
			submit(ref4.current)
		end,
		onBack = onNavigateBack,
		inputRef = ref5,
		scrollRef = ref6,
		status = status,
		showLanding = showLanding,
		recommendations = tiles,
		results = tiles2,
		hasMore = hasMore,
		showLoadMore = showLoadMore,
		onMore = onMore,
		onRetry = function()
			local current = ref.current
			if current.status == "error" then
				request(current.query, current.cursor)
			end
		end,
		cellSize = udim,
		columns = columns,
		onSizeChanged = function(guiObject)
			setState3(guiObject.AbsoluteSize.X)
		end,
		onScrolled = onLayoutOrScrollChanged,
		onLayoutChanged = onLayoutOrScrollChanged,
		padding = padding,
		gap = UDim.new(0, tokens.Gap.Small),
		labels = {
			search = localization.search,
			recommended = recommended,
			empty = localization.empty,
			error = localization.error,
			retry = localization.retry,
			more = localization.more,
			cancel = localization.cancel,
		},
		presentation = presentation,
		onCancel = data.onBack,
		selectedSource = if result then result.source else nil,
		selectedIndex = if result then result.index else 1,
		backEventHandlers = {
			[FocusNavigationUtils.FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					onNavigateBack()
					object:cancel()
				end),
			},
		},
		onOpenRecommendations = function()
			for itemPosition, id in ids do
				local moment = data.provider.getMoment(id)
				if moment ~= nil then
					if FFlagMomentsSearchInterface then
						local state = {
							momentId = id,
							itemPosition = tostring(itemPosition),
						}
						local feedItemId = moment.recommendationMetadata.feedItemId
						if feedItemId ~= nil and feedItemId ~= "" then
							state.feedItemId = feedItemId
						end
						logSearchEvent(EventNames.SearchRecommendationPressed, state) -- inferred equivalent call
						reportMomentsSearchAction("recommendation_pressed")
					end
					setState4({ ids = table.clone(ids), id = id })
					return
				end
			end
		end,
		onCloseViewer = function()
			setState4(nil)
		end,
		playbackActive = playbackActive,
		bottomInset = data.bottomInset or 0,
		isFocusable = isFocusable,
	}

	return v
end

return useMomentSearchViewModel