local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent

local React = require(parent.React)
local ViewRecycler = require(parent.ViewRecycler)

local RecycledFeedRowContext = require(script.Parent.RecycledFeedRowContext)
local useRecycledFeedViewModel = require(script.Parent.useRecycledFeedViewModel)

local function RecycledFeedView(props)
	return React.createElement("Frame", {
		Size = props.Size or UDim2.fromScale(1, 1),
		LayoutOrder = props.LayoutOrder,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = props.clipsDescendants,
	}, {
		UIPadding = if props.horizontalPadding > 0
			then React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, props.horizontalPadding),
				PaddingRight = UDim.new(0, props.horizontalPadding),
			})
			else nil,

		RowContext = React.createElement(RecycledFeedRowContext.Provider, {
			value = props.rowContext,
		}, {
			List = if props.layout
				then React.createElement(ViewRecycler.VirtualList, {
					data = props.data,
					layout = props.layout,
					axis = ViewRecycler.Axis.Y,
					itemType = props.itemType,
					overscan = props.overscan,
					listRef = props.listRef,
					scrollingFrameRef = props.scrollingFrameRef,
					scrollingFrameProps = props.scrollingFrameProps,
					onScrollOffsetChanged = props.onScrollOffsetChanged,
					onVisibleRangeChanged = props.onVisibleRangeChanged,
					onEndReached = props.onEndReached,
					endReachedThreshold = props.endReachedThreshold,
					tag = props.tag,
				})
				else nil,
		}),
	})
end

return RecycledFeedView