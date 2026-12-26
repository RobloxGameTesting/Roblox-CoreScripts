local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local LibraryTile = require(script.Parent.Parent.LibraryTile)
local LibraryTypes = require(script.Parent.Parent.LibraryTypes)
local useHardwareInsets = require(BuildExperience.Components.ChatSheet.useHardwareInsets)

local ScrollView = Foundation.ScrollView
local Skeleton = Foundation.Skeleton
local View = Foundation.View

local Radius = Foundation.Enums.Radius
local ScrollBarVisibility = Foundation.Enums.ScrollBarVisibility

local function LibraryGridView(props)
	local tokens = Foundation.Hooks.useTokens()
	local bottom = useHardwareInsets().bottom
	local medium = tokens.Gap.Medium
	local scaledValue = Foundation.Hooks.useScaledValue(180)
	local size_1200 = tokens.Size.Size_1200
	local state, setState = React.useState(Vector2.zero)

	local count = math.max(3, math.ceil((state.X + medium) / (scaledValue + medium)))
	local x = math.max(0, state.X - medium * (count - 1))
	local xOffset = math.floor(x / count)
	local yOffset = xOffset + size_1200
	local v = if props.isLoading then count else #props.items
	local rounded = math.ceil(v / count)
	local yOffset2 = math.max(0, rounded * yOffset + math.max(0, rounded - 1) * medium)

	local callback = React.useCallback(function()
		if props.hasMore then
			props.onLoadMore()
		end
	end, { props.hasMore, props.onLoadMore })

	React.useEffect(function()
		if props.hasMore and state.Y > 0 and yOffset2 <= state.Y then
			callback()
		end
	end, { state.Y, yOffset2, props.hasMore, callback })

	local onCanvasPositionChanged = React.useCallback(function(scrollingFrame)
		if not props.hasMore or yOffset <= 0 then
			return
		end
		local y = scrollingFrame.CanvasPosition.Y + scrollingFrame.AbsoluteWindowSize.Y
		local y2 = scrollingFrame.AbsoluteCanvasSize.Y - yOffset
		if y >= y2 then
			callback()
		end
	end, { yOffset, props.hasMore, callback })

	local children = {}
	if props.isLoading then
		for i = 1, count do
			children[tostring(i)] = React.createElement(View, {
				LayoutOrder = i,
				Size = UDim2.fromOffset(xOffset, yOffset),
				tag = "col gap-small",
				testId = `Library.Category.Skeleton.{i}`,
			}, {
				Thumbnail = React.createElement(Skeleton, {
					LayoutOrder = 1,
					Size = UDim2.new(1, 0, 1, -size_1200),
					radius = Radius.Medium,
				}),
				Title = React.createElement(Skeleton, {
					LayoutOrder = 2,
					Size = UDim2.new(0.75, 0, 0, tokens.Size.Size_500),
					radius = Radius.Small,
				}),
			})
		end
	else
		for layoutOrder, item in props.items do
			local tileKey = item.tileKey or item.itemId or item.displayName
			children[tileKey] = React.createElement(View, {
				LayoutOrder = layoutOrder,
				Size = UDim2.fromOffset(xOffset, yOffset),
			}, {
				Tile = React.createElement(LibraryTile, {
					tileKey = item.tileKey,
					itemId = item.itemId,
					itemKind = item.itemKind,
					isFolder = item.isFolder,
					folderPreview = item.folderPreview,
					displayName = item.displayName,
					unavailableText = item.unavailableText,
					thumbnail = item.thumbnail,
					model = item.model,
					onActivated = item.onActivated,
					isSoundPlaying = item.isSoundPlaying,
					onTogglePlayback = item.onTogglePlayback,
					Size = UDim2.fromScale(1, 1),
					mediaSize = UDim2.new(1, 0, 1, -size_1200),
				}),
			})
		end
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		onAbsoluteSizeChanged = function(guiObject)
			setState(guiObject.AbsoluteSize)
		end,
		tag = "size-full",
		testId = "Library.Category.Grid",
	}, {
		Scroll = React.createElement(ScrollView, {
			BorderSizePixel = 0,
			onCanvasPositionChanged = onCanvasPositionChanged,
			scrollingFrameRef = props.scrollingFrameRef,
			scroll = {
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(1, 0, 0, yOffset2),
				ScrollingDirection = Enum.ScrollingDirection.Y,
				scrollBarVisibility = ScrollBarVisibility.None,
			},
			tag = "size-full",
			testId = "Library.Category.Grid.Scroll",
		}, {
			Content = React.createElement(View, {
				padding = { bottom = UDim.new(0, bottom) },
				tag = "size-full-0 auto-y",
				testId = "Library.Category.Grid.Content",
			}, {
				Layout = React.createElement("UIGridLayout", {
					CellPadding = UDim2.fromOffset(medium, medium),
					CellSize = UDim2.fromOffset(xOffset, yOffset),
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				Items = React.createElement(React.Fragment, nil, children),
			}),
		}),
	})
end

return LibraryGridView