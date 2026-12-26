local AppPageShell = script:FindFirstAncestor("AppPageShell")
local parent = AppPageShell.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local ViewRecycler = require(parent.ViewRecycler)
local Foundation = require(parent.Foundation)
local useAnimateScrollViewToSelection = require(parent.AppBlox).useAnimateScrollViewToSelection
local useLastInputMode = require(parent.FocusNavigationUtils).useLastInputMode
local CollectionLayoutStoreProvider = require(parent.CollectionViews).CollectionLayoutStoreProvider
local isSubjectToDesktopPolicies = require(parent.SharedFlags).isSubjectToDesktopPolicies

local PageListItemView = require(AppPageShell.PageListItemView)
local PageTypes = require(AppPageShell.PageTypes)
local createPageScrollStore = require(AppPageShell.createPageScrollStore)

local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local estimationPolicy = table.freeze({
	recordMeasurementAndShouldUpdateEstimates = function(_: number): boolean
		return false
	end,
})

local recyclableComponent

local function getRecyclableRow()
	if recyclableComponent == nil then
		recyclableComponent = ViewRecycler.createRecyclableComponent(function(props)
			return React.createElement(PageListItemView, props)
		end, {
			readiness = "ReadyOnCommit",
			hideWhilePending = true,
		})
	end
	return recyclableComponent
end

local function getItemKey(p)
	return p.itemKey
end

local function SelectionScroll(p)
	useAnimateScrollViewToSelection(p.scrollingFrameRef, 0.4)
	return nil
end

local function createSpacerRender(size) -- 3 equivalent calls inferred from this helper
	return function()
		return React.createElement("Frame", {
			Size = size,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		})
	end
end

local function PageListContent(props)
	local scrollStore = props.scrollStore
	local items = props.items
	local tag = props.tag
	local scrollingFrameRef = props.scrollingFrameRef

	local signalState = SignalsReact.useSignalState(scrollStore.getScrollingFrame)
	local contentTopPadding = props.contentTopPadding or 0
	local contentBottomPadding = props.contentBottomPadding or 0
	local chromeDisplacement = props.chromeDisplacement
	local itemSpacing = props.itemSpacing

	local container, setContainer = React.useState(nil)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(1)
	local onVisibleRangeChanged = React.useCallback(function(p)
		ref2.current = p.firstIndex
	end, {})

	local ref3 = React.useRef(nil)
	if ref3.current == nil then
		ref3.current = ViewRecycler.Layout.measured({
			estimatedItemLength = 120,
			estimationPolicy = estimationPolicy,
		})
	end
	local current = ref3.current
	React.useEffect(function()
		return function()
			current.destroy()
		end
	end, { current })

	local spacerRender = React.useMemo(function()
		if chromeDisplacement ~= nil then
			return createSpacerRender(chromeDisplacement:map(function(value: number) -- inferred equivalent call
				return UDim2.new(1, 0, 0, contentTopPadding + value)
			end))
		end
		if contentTopPadding > 0 then
			return createSpacerRender(UDim2.new(1, 0, 0, contentTopPadding)) -- inferred equivalent call
		end
		return nil
	end, { chromeDisplacement, contentTopPadding })

	local spacerRender2 = React.useMemo(function()
		if contentBottomPadding > 0 then
			return createSpacerRender(UDim2.new(1, 0, 0, contentBottomPadding)) -- inferred equivalent call
		end
		return nil
	end, { contentBottomPadding })

	local items2 = React.useMemo(function()
		local result = table.create(#items + 2)
		if spacerRender ~= nil then
			table.insert(result, { itemKey = "__PageListContent.TopSpacer", render = spacerRender })
		end
		for i, item in items do
			table.insert(result, {
				itemKey = item.key,
				render = item.render,
				tag = tag,
				paddingTop = item.spacingBefore or (if i > 1 then itemSpacing else nil),
				zIndex = item.zIndex,
			})
		end
		if spacerRender2 ~= nil then
			table.insert(result, { itemKey = "__PageListContent.BottomSpacer", render = spacerRender2 })
		end
		return result
	end, { items, tag, itemSpacing, spacerRender, spacerRender2 })

	React.useEffect(function()
		if chromeDisplacement == nil then
			return nil
		end
		local lastValue = chromeDisplacement:getValue()
		return React.__subscribeToBinding(chromeDisplacement, function(p: number)
			local difference = p - lastValue
			lastValue = p
			local current = ref.current
			if difference ~= 0 and current ~= nil and ref2.current > 1 then
				current.scrollBy(-difference)
			end
		end)
	end, { chromeDisplacement })

	local scrollingFrameRef2 = React.useCallback(function(p)
		scrollingFrameRef.current = p
		scrollStore.setScrollingFrame(p)
	end, { scrollingFrameRef, scrollStore })

	React.useEffect(function()
		if signalState == nil then
			return nil
		end
		local signalState2 = signalState
		local function syncCanvasPosition() -- 1 equivalent call inferred from this helper
			scrollStore.setCanvasPositionFromScrollingFrame(signalState2)
		end
		local function syncExtents() -- 1 equivalent call inferred from this helper
			scrollStore.setExtentsFromScrollingFrame(signalState2)
		end

		syncCanvasPosition() -- inferred equivalent call
		syncExtents() -- inferred equivalent call

		local connections = {
			signalState2:GetPropertyChangedSignal("CanvasPosition"):Connect(syncCanvasPosition),
			signalState2:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(syncExtents),
			signalState2:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(syncExtents),
		}
		return function()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { signalState, scrollStore })

	local flag = useLastInputMode() ~= "Cursor"
	local tokens = useTokens()
	local scrollingFrameProps = React.useMemo(function()
		return {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ScrollingEnabled = not flag,
			Selectable = false,
			ScrollBarThickness = if isSubjectToDesktopPolicies() then 4 else 0,
			ScrollBarImageColor3 = tokens.Color.Shift.Shift_400.Color3,
			ScrollBarImageTransparency = 0,
			ElasticBehavior = Enum.ElasticBehavior.Always,
		}
	end, { flag, tokens })

	return React.createElement("Frame", {
		Size = props.size or UDim2.fromScale(1, 1),
		LayoutOrder = props.layoutOrder,
		ZIndex = props.zIndex,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, {
		SelectionScroll = if signalState ~= nil
			then React.createElement(SelectionScroll, { scrollingFrameRef = scrollingFrameRef })
			else nil,

		FlexItem =
			if props.flexMode ~= nil then React.createElement("UIFlexItem", { FlexMode = props.flexMode }) else nil,

		LayoutProbe = React.createElement(View, {
			tag = `size-full-0 {tag or ""}`,
			ref = setContainer,
		}),

		Layout = React.createElement(CollectionLayoutStoreProvider, { container = container }, {
			Sidecars = if props.sidecarSlot ~= nil and signalState ~= nil
				then React.createElement(React.Fragment, nil, props.sidecarSlot)
				else nil,

			List = React.createElement(ViewRecycler.VirtualList, {
				axis = ViewRecycler.Axis.Y,
				data = { items = items2, getItemKey = getItemKey },
				itemType = getRecyclableRow(),
				layout = current,
				listRef = ref,
				onVisibleRangeChanged = onVisibleRangeChanged,
				scrollingFrameRef = scrollingFrameRef2,
				scrollingFrameProps = scrollingFrameProps,
			}),
		}),
	})
end

return React.memo(PageListContent)