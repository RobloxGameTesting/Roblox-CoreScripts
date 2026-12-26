local AppPageShell = script:FindFirstAncestor("AppPageShell")
local parent = AppPageShell.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local View = Foundation.View
local useDeviceInsets = Responsive.useDeviceInsets

local PageConstants = require(AppPageShell.PageConstants)
local PageContext = require(AppPageShell.PageContext)
local PageStickyHeader = require(AppPageShell.PageStickyHeader)
local PageTypes = require(AppPageShell.PageTypes)
local PageWholeContent = require(AppPageShell.PageWholeContent)
local PullToRefreshSpinner = require(AppPageShell.PullToRefreshSpinner)
local createFeedContextAdapter = require(AppPageShell.createFeedContextAdapter)
local createPageScrollStore = require(AppPageShell.createPageScrollStore)
local resolveCompositionTags = require(AppPageShell.resolveCompositionTags)
local computeStickyOffset = require(AppPageShell.computeStickyOffset)

local SharedFlags = require(parent.SharedFlags)
local FFlagAppPageShellScrollTelemetry = SharedFlags.FFlagAppPageShellScrollTelemetry
local FFlagSduiPageListContent = SharedFlags.FFlagSduiPageListContent

local PageContentMode = PageConstants.PageContentMode

local v = table.freeze({
	contentMode = PageContentMode.Scroll,
	content = table.freeze({}),
})

local function buildTag(p: string, p2: string?): string -- 2 equivalent calls inferred from this helper
	return if p2 then `{p} {p2}` else p
end

local function Page(props, ref)
	local contentConfig = props.contentConfig or v
	local contentMode = contentConfig.contentMode
	local onScrollToEnd = props.onScrollToEnd
	local onScrollToEndThreshold = props.onScrollToEndThreshold
	local composition = props.composition
	local chrome = props.chrome
	local stickyHeaderSlot = props.stickyHeaderSlot

	local height = if chrome then chrome.height else 0
	local scrollAwayHeight = if chrome then chrome.scrollAwayHeight or chrome.height else 0
	local liveHeightBinding = if chrome then chrome.liveHeightBinding else nil

	local top = useDeviceInsets().top
	local chromeDisplacement = React.useMemo(function()
		if liveHeightBinding == nil or height <= 0 then
			return nil
		end
		return liveHeightBinding:map(function(value: number): number
			local stickyOffset = computeStickyOffset(value, scrollAwayHeight, top)
			return math.clamp(-stickyOffset, 0, height)
		end)
	end, { liveHeightBinding, height, scrollAwayHeight, top })

	local ref2 = React.useRef(onScrollToEnd)
	ref2.current = onScrollToEnd

	local scrollPerformanceIntervalName = props.scrollPerformanceIntervalName

	local pageScrollStore = React.useMemo(function()
		return createPageScrollStore(if FFlagAppPageShellScrollTelemetry then scrollPerformanceIntervalName else nil)
	end, {})

	local ref3 = React.useRef(nil)

	local onRefresh = props.onRefresh
	local v2 = onRefresh ~= nil
	if FFlagSduiPageListContent then
		local flag = onRefresh ~= nil
		local isList = contentMode == PageContentMode.List

		local computed = React.useMemo(function()
			return Signals.createComputed(function(p)
				return flag and (not isList or pageScrollStore.getScrollingFrame(p) ~= nil)
			end)
		end, { pageScrollStore, flag, isList })
		v2 = SignalsReact.useSignalState(computed)
	end

	local feedContextAdapter = React.useMemo(function()
		return createFeedContextAdapter(pageScrollStore, ref3)
	end, { pageScrollStore, ref3 })

	React.useEffect(function()
		return function()
			feedContextAdapter.destroy()
		end
	end, { feedContextAdapter })

	React.useEffect(function()
		pageScrollStore.setEndReachedThreshold(onScrollToEndThreshold)
	end, { pageScrollStore, onScrollToEndThreshold })

	React.useEffect(function()
		return Signals.createEffect(function(p)
			if pageScrollStore.getIsEndReached(p) and ref2.current ~= nil then
				ref2.current()
			end
		end)
	end, { pageScrollStore })

	local padding = React.useMemo(function()
		if height <= 0 then
			return nil
		end
		if chromeDisplacement ~= nil then
			return table.freeze({
				top = chromeDisplacement:map(function(value: number)
					return UDim.new(0, height - value)
				end),
			})
		end
		return table.freeze({ top = UDim.new(0, height) })
	end, { height, chromeDisplacement })

	local value = React.useMemo(function()
		return {
			scrollViewPositionChangedSignal = feedContextAdapter.scrollViewPositionChangedSignal,
			verticalScrollingFrameRef = feedContextAdapter.verticalScrollingFrameRef,
			scrollStore = pageScrollStore,
			contentMode = contentMode,
		}
	end, { pageScrollStore, feedContextAdapter, contentMode })

	local compositionTags = React.useMemo(function()
		return resolveCompositionTags(composition)
	end, { composition })

	local content

	if FFlagSduiPageListContent and contentMode == PageContentMode.List then
		local PageListContent = require(AppPageShell.PageListContent)
		local content2 = contentConfig.content
		content = React.createElement(PageListContent, {
			scrollStore = pageScrollStore,
			scrollingFrameRef = ref3,
			items = content2.items,
			itemSpacing = content2.itemSpacing,
			sidecarSlot = content2.sidecarSlot,
			contentTopPadding = props.contentTopPadding,
			contentBottomPadding = props.contentBottomPadding,
			chromeDisplacement = chromeDisplacement,
			tag = compositionTags.body,
			size = UDim2.new(1, 0, 0, 0),
			flexMode = Enum.UIFlexMode.Fill,
			layoutOrder = 3,
			zIndex = 1,
		})
		if content2.wrapper ~= nil then
			content = React.createElement(content2.wrapper, nil, content)
		end
	else
		local content2 = contentConfig.content
		content = React.createElement(PageWholeContent, {
			scrollStore = pageScrollStore,
			scrollingFrameRef = ref3,
			slots = content2.contentSlot,
			contentTopPadding = props.contentTopPadding,
			contentBottomPadding = props.contentBottomPadding,
			chromeDisplacement = chromeDisplacement,
			tag = compositionTags.body,
			size = UDim2.new(1, 0, 0, 0),
			flexMode = Enum.UIFlexMode.Fill,
			layoutOrder = 3,
			zIndex = 1,
		})
	end

	local refresh
	if v2 then
		refresh = React.createElement(PullToRefreshSpinner, {
			onRefresh = onRefresh,
			scrollingFrameRef = ref3,
			appEventName = props.appEventName,
			LayoutOrder = 2,
		})
	end

	local hasKey = stickyHeaderSlot ~= nil and next(stickyHeaderSlot) ~= nil

	return React.createElement(PageContext.Provider, { value = value }, {
		ChromeInset = React.createElement(View, {
			tag = "col size-full",
			padding = padding,
		}, {
			Root = React.createElement(View, {
				tag = buildTag("col size-full", compositionTags.root), -- inferred equivalent call
				ref = ref,
			}, {
				Sticky = if hasKey
					then React.createElement(PageStickyHeader, {
						slots = stickyHeaderSlot,
						chromeHeight = scrollAwayHeight,
						backgroundStyle = props.stickyBackgroundStyle,
						tag = buildTag("col size-full-0 auto-y", compositionTags.header), -- inferred equivalent call
						topPadding = props.stickyTopPadding,
					})
					else nil,

				Refresh = refresh,
				Content = content,
			}),
		}),
	})
end

return React.memo(React.forwardRef(Page))