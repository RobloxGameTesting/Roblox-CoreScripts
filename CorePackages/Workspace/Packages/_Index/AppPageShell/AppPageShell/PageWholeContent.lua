local AppPageShell = script:FindFirstAncestor("AppPageShell")
local parent = AppPageShell.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useAnimateScrollViewToSelection = require(parent.AppBlox).useAnimateScrollViewToSelection
local useLastInputMode = require(parent.FocusNavigationUtils).useLastInputMode
local CollectionLayoutStoreProvider = require(parent.CollectionViews).CollectionLayoutStoreProvider

local PageTypes = require(AppPageShell.PageTypes)
local createPageScrollStore = require(AppPageShell.createPageScrollStore)

local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local SharedFlags = require(parent.SharedFlags)
local FFlagSduiPageCanvasCollectionLayout = SharedFlags.FFlagSduiPageCanvasCollectionLayout
local isSubjectToDesktopPolicies = SharedFlags.isSubjectToDesktopPolicies

local function PageWholeContent(props)
	local scrollStore = props.scrollStore
	local slots = props.slots
	local contentTopPadding = props.contentTopPadding
	local contentBottomPadding = props.contentBottomPadding
	local chromeDisplacement = props.chromeDisplacement
	local scrollingFrameRef = props.scrollingFrameRef
	local state
	local setState
	if FFlagSduiPageCanvasCollectionLayout then
		state, setState = React.useState(nil)
	end

	useAnimateScrollViewToSelection(scrollingFrameRef, 0.4)
	local flag = useLastInputMode() ~= "Cursor"

	local tokens = useTokens()
	local scrollBarThickness = if isSubjectToDesktopPolicies() then 4 else 0

	local ref = React.useCallback(function(p)
		scrollStore.setScrollingFrame(p)
		scrollingFrameRef.current = p
	end, { scrollStore, scrollingFrameRef })

	local slots2 = React.useMemo(function()
		if slots == nil then
			return nil
		end
		local slots2 = {}
		for k, slot in slots do
			slots2[`Content{k}`] = slot
		end
		return slots2
	end, { slots })

	local size = React.useMemo(function()
		if chromeDisplacement == nil then
			return UDim2.new(1, 0, 0, contentTopPadding or 0)
		end
		return chromeDisplacement:map(function(value: number)
			return UDim2.new(1, 0, 0, (contentTopPadding or 0) + value)
		end)
	end, { chromeDisplacement, contentTopPadding })

	local children = {
		TopSpacer = if contentTopPadding and contentTopPadding > 0 or chromeDisplacement ~= nil
			then React.createElement("Frame", {
				Size = size,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				LayoutOrder = 1,
			})
			else nil,

		Content = React.createElement(
			View,
			{ tag = "col size-full-0 auto-y", LayoutOrder = 2 },
			slots2
		),
		BottomSpacer = if contentBottomPadding and contentBottomPadding > 0
			then React.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, contentBottomPadding),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				LayoutOrder = 3,
			})
			else nil,
	}

	if FFlagSduiPageCanvasCollectionLayout then
		children = React.createElement(CollectionLayoutStoreProvider, { container = state }, children)
	end

	local v = {
		Canvas = React.createElement(View, {
			tag = `col size-full-0 auto-y {props.tag or ""}`,
			ref = if FFlagSduiPageCanvasCollectionLayout then setState else nil,
		}, children),
	}
	return React.createElement("ScrollingFrame", {
		Size = props.size or UDim2.fromScale(1, 1),
		LayoutOrder = props.layoutOrder,
		ZIndex = props.zIndex,
		AutoLocalize = false,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(1, 0, 0, 0),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollingEnabled = not flag,
		Selectable = false,
		ClipsDescendants = true,

		ScrollBarThickness = scrollBarThickness,
		ScrollBarImageColor3 = tokens.Color.Shift.Shift_400.Color3,
		ScrollBarImageTransparency = 0,
		ElasticBehavior = Enum.ElasticBehavior.Always,
		[React.Change.CanvasPosition] = scrollStore.setCanvasPositionFromScrollingFrame,
		[React.Change.AbsoluteCanvasSize] = scrollStore.setExtentsFromScrollingFrame,
		[React.Change.AbsoluteWindowSize] = scrollStore.setExtentsFromScrollingFrame,
		ref = ref,
	}, {
		FlexItem =
			if props.flexMode ~= nil then React.createElement("UIFlexItem", { FlexMode = props.flexMode }) else nil,

		Canvas = v.Canvas,
	})
end

return React.memo(PageWholeContent)