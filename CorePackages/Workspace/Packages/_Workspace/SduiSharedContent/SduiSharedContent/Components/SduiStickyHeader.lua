local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Divider = Foundation.Divider
local Orientation = Foundation.Enums.Orientation
local SduiCompat = require(parent.SduiCompat)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local useScrollAwayHeaderPosition = SduiSharedUtilities.useScrollAwayHeaderPosition

local buildSduiFeedChildren = require(SduiSharedContent.Components.buildSduiFeedChildren)

local function buildWrappedItems(props)
	return buildSduiFeedChildren({
		configs = props.stickyItems,
		sduiContext = props.sduiContext,
		debugName = props.debugName or "StickyHeader",
		componentType = "StickyHeader",
		extraLocalProps = props.extraLocalProps,
		impressionsTag = props.impressionsTag,
		negateImpressionIndex = true,
		selectionBehaviorLeft = props.selectionBehaviorLeft,
		selectionBehaviorRight = props.selectionBehaviorRight,
	})
end

local function SduiStickyHeader(props)
	local wrappedItems = buildWrappedItems(props)

	local size, setSize = React.useBinding(UDim2.new(1, 0, 0, 0))
	local scrollAway = props.sduiContext.scrollAway
	local scrollAwayHeight = if scrollAway then scrollAway.scrollAwayHeight else nil
	local position = useScrollAwayHeaderPosition({
		enabled = scrollAway ~= nil,
		scrollAwayHeight = scrollAwayHeight,
		headerHeightBinding = if scrollAway then scrollAway.headerHeightBinding else nil,
	})
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setSize(UDim2.new(1, 0, 0, guiObject.AbsoluteSize.Y))
	end, {})

	local clampedScrollAwayHeight = if scrollAwayHeight then math.max(0, scrollAwayHeight) else 0
	local size2 = React.useMemo(function()
		return size:map(function(udim: UDim2)
			return UDim2.new(1, 0, 0, udim.Y.Offset + clampedScrollAwayHeight)
		end)
	end, { size, clampedScrollAwayHeight })

	if next(wrappedItems) == nil then
		return nil
	end

	local backgroundStyle = props.backgroundStyle
	return React.createElement("Frame", {
		Size = size,
		LayoutOrder = props.layoutOrder or 1,
		ZIndex = props.zIndex or 1,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = false,
	}, {
		Translation = React.createElement("Frame", {
			Size = size,
			Position = position,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = false,
		}, {
			Background = React.createElement("Frame", {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 0, 1, 0),
				Size = size2,
				BackgroundColor3 = if backgroundStyle then backgroundStyle.Color3 else nil,
				BackgroundTransparency =
					if backgroundStyle and backgroundStyle.Transparency ~= nil then backgroundStyle.Transparency else 0,
				BorderSizePixel = 0,
				ZIndex = 0,
			}),

			Content = React.createElement(View, {
				tag = props.contentTag,
				Size = UDim2.fromScale(1, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				onAbsoluteSizeChanged = onAbsoluteSizeChanged,
				layout = {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
				},
			}, {
				TopSpacer = if props.paddingTop and props.paddingTop > 0
					then React.createElement("Frame", {
						Size = UDim2.new(1, 0, 0, props.paddingTop),
						BackgroundTransparency = 1,
						LayoutOrder = 1,
					})
					else nil,

				StickyContent = React.createElement(View, {
					tag = "size-full-0 auto-y",
					LayoutOrder = 2,
					layout = {
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, props.gapBetweenItems),
					},
				}, wrappedItems),
				BottomSpacer = if props.paddingBottom and props.paddingBottom > 0
					then React.createElement("Frame", {
						Size = UDim2.new(1, 0, 0, props.paddingBottom),
						BackgroundTransparency = 1,
						LayoutOrder = 3,
					})
					else nil,

				StickyDivider = React.createElement(Divider, {
					orientation = Orientation.Horizontal,
					LayoutOrder = 4,
				}),
			}),
		}),
	})
end

return React.memo(SduiStickyHeader)