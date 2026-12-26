local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local ViewRecycler = require(parent.ViewRecycler)

local PeoplePickerListView = require(script.Parent.PeoplePickerListView)
local ShareSheetConstants = require(ShareSheet.ShareSheetConstants)
local usePeoplePickerListItemViewModel = require(script.Parent.usePeoplePickerListItemViewModel)
local usePeoplePickerListViewModel = require(script.Parent.usePeoplePickerListViewModel)
local usePeoplePickerPagination = require(ShareSheet.Components.PeoplePicker.usePeoplePickerPagination)

local useTokens = Foundation.Hooks.useTokens

local function PeoplePickerListItem(p)
	local peoplePickerListItemViewModel = usePeoplePickerListItemViewModel(p)

	return React.createElement(PeoplePickerListView.Item, peoplePickerListItemViewModel)
end

local function getItemKey(data): string
	if data.kind == "conversation" then
		return `item--{data.item.id}`
	end

	return `skeleton--{data.index}`
end

local function ConversationRowView(props)
	local signalState = SignalsReact.useSignalState(props.itemSignal)
	local item = signalState.item

	return React.createElement(PeoplePickerListItem, {
		description = item.description,
		isLoading = item.isLoading,
		isSelected = item.isSelected,
		primaryUserId = item.primaryUserId,
		secondUserId = item.secondUserId,
		title = item.displayName,
		onActivated = function()
			signalState.onConversationActivated(item.id)
		end,
		testId = `share-sheet-people-picker-row--{item.id}`,
	})
end

local function SkeletonRowView(props)
	local signalState = SignalsReact.useSignalState(props.itemSignal)

	return React.createElement(PeoplePickerListItem, {
		description = "",
		isLoading = true,
		isSelected = false,
		primaryUserId = "",
		title = "",
		onActivated = function() end,
		testId = `share-sheet-people-picker-skeleton--{signalState.index}`,
	})
end

local recyclableView = ViewRecycler.createRecyclableView(ConversationRowView)
local recyclableView2 = ViewRecycler.createRecyclableView(SkeletonRowView)

local function getItemType(p)
	return if p.kind == "conversation" then recyclableView else recyclableView2
end

local function useMeasuredLayout(estimatedItemLength: number)
	local measured = React.useMemo(function()
		return ViewRecycler.Layout.measured({ estimatedItemLength = estimatedItemLength })
	end, { estimatedItemLength })

	React.useEffect(function()
		return function()
			measured.destroy()
		end
	end, { measured })

	return measured
end

local function PeoplePickerVirtualizedList(props)
	local tokens = useTokens()
	local items = React.useMemo(function()
		local len = #props.items
		local result = table.create(len + props.skeletonCount)
		for k, item in props.items do
			result[k] = {
				kind = "conversation",
				item = item,
				onConversationActivated = props.onConversationActivated,
			}
		end
		for i = 1, props.skeletonCount do
			result[len + i] = {
				kind = "skeleton",
				index = i,
			}
		end
		return result
	end, { props.items, props.onConversationActivated, props.skeletonCount })
	local data = React.useMemo(function()
		return {
			items = items,
			getItemKey = getItemKey,
		}
	end, { items })
	local itemLayoutMetrics = PeoplePickerListView.getItemLayoutMetrics(tokens)
	local layout = useMeasuredLayout(itemLayoutMetrics.estimatedRowHeight)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(props.scrollResetQuery)
	React.useEffect(function()
		if ref2.current == props.scrollResetQuery then
			return
		end
		ref2.current = props.scrollResetQuery

		local current = ref.current
		if current then
			current.scrollToOffset(0)
		end
	end, { props.scrollResetQuery })

	return React.createElement(ViewRecycler.VirtualList, {
		data = data,
		layout = layout,
		axis = ViewRecycler.Axis.Y,
		itemType = getItemType,
		overscan = math.max(0, ShareSheetConstants.FIntShareSheetPeoplePickerOverscanRows),
		endReachedThreshold = props.paginationProps.endReachedThreshold,
		listRef = ref,
		onContentLengthChanged = props.paginationProps.onContentLengthChanged,
		onEndReached = props.paginationProps.onEndReached,
		onScrollOffsetChanged = props.paginationProps.onScrollOffsetChanged,
		onViewportChanged = props.paginationProps.onViewportChanged,
		scrollingFrameRef = props.paginationProps.scrollingFrameRef,
		scrollingFrameProps = {
			Name = "ShareSheetPeoplePickerScrollingFrame",
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 0,
			Selectable = false,
		},
	})
end

return PeoplePickerVirtualizedList