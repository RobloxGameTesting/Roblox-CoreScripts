local MusicPicker = script:FindFirstAncestor("MusicPicker")
local parent = MusicPicker.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Button = Foundation.Button
local Icon = Foundation.Icon
local Radius = Foundation.Enums.Radius
local ScrollBarVisibility = Foundation.Enums.ScrollBarVisibility
local ScrollView = Foundation.ScrollView
local Skeleton = Foundation.Skeleton
local Text = Foundation.Text
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local MusicPickerRow = require(MusicPicker.Components.MusicPickerRow)
local MusicPickerTypes = require(MusicPicker.Types.MusicPickerTypes)

local function MusicPickerList(props)
	local tokens = useTokens()
	local content = props.content
	local emptyState = content.emptyState
	local onLoadMore = content.onLoadMore
	local isLoadingMore = content.isLoadingMore == true

	local ref = React.useRef(nil)
	local callback = React.useCallback(function(scrollingFrame)
		if onLoadMore == nil or isLoadingMore then
			return
		end
		local y = scrollingFrame.AbsoluteCanvasSize.Y
		local y2 = scrollingFrame.AbsoluteWindowSize.Y

		if y <= 0 or y2 <= 0 then
			return
		end
		local y3 = scrollingFrame.CanvasPosition.Y + y2
		if y3 >= y - 128 then
			onLoadMore()
		end
	end, { onLoadMore, isLoadingMore })

	React.useEffect(function()
		local current = ref.current
		if current ~= nil then
			callback(current)
		end
	end, { callback, #content.items })

	if content.status == "success" and #content.items == 0 and emptyState ~= nil then
		return React.createElement(View, {
			LayoutOrder = props.LayoutOrder,
			flexItem = { FlexMode = Enum.UIFlexMode.Shrink },
			testId = "saved-empty-state",
			tag = "col align-x-center align-y-center gap-xxlarge size-full padding-bottom-xxlarge",
		}, {
			Graphic = React.createElement(
				View,
				{ LayoutOrder = 1, tag = "size-3000" },
				{
					Tile = React.createElement(View, {
						Rotation = -15,
						testId = "saved-empty-state-tile",
						tag = "position-center-center anchor-center-center size-2400 stroke-thick stroke-muted radius-medium",
					}),
					Icon = React.createElement(Icon, {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						name = emptyState.icon,
						size = tokens.Size.Size_1200,
						style = tokens.Color.Content.Emphasis,
						testId = "saved-empty-state-icon",
					}),
				}
			),
			Copy = React.createElement(
				View,
				{ LayoutOrder = 2, tag = "col align-x-center gap-small size-full-0 auto-y" },
				{
					Title = React.createElement(Text, {
						LayoutOrder = 1,
						Text = emptyState.title,
						tag = "size-full-0 auto-y text-heading-small text-wrap text-align-x-center content-emphasis",
					}),
					Subtitle = React.createElement(Text, {
						LayoutOrder = 2,
						Text = emptyState.subtitle,
						tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-center content-default",
					}),
				}
			),
		})
	end

	local children

	if content.status == "loading" then
		local children2 = {}
		for i = 1, 6 do
			children2[`Skeleton{i}`] = React.createElement(Skeleton, {
				LayoutOrder = i,
				radius = Radius.Medium,
				Size = UDim2.new(1, 0, 0, 64),
			})
		end
		children = children2
	elseif content.status == "error" then
		children = {
			Error = React.createElement(Text, {
				LayoutOrder = 1,
				Text = content.errorText or "",
				tag = "size-full-0 auto-y padding-top-large text-body-medium text-align-x-center content-default",
			}),
			Retry = if content.onRetry ~= nil
				then React.createElement(Button, {
					LayoutOrder = 2,
					onActivated = content.onRetry,
					size = Foundation.Enums.InputSize.Small,
					text = content.retryText or "",
					variant = Foundation.Enums.ButtonVariant.Standard,
				})
				else nil,
		}
	elseif content.status == "success" and #content.items == 0 then
		children = {
			Empty = React.createElement(Text, {
				LayoutOrder = 1,
				Text = content.emptyText or "",
				tag = "size-full-0 auto-y padding-top-large text-body-medium text-align-x-center content-default",
			}),
		}
	elseif #content.items > 0 then
		local children2 = {}
		for layoutOrder, item in content.items do
			children2[tostring(item.id)] = React.createElement(MusicPickerRow, {
				item = item,
				layoutOrder = layoutOrder,
				onSelect = props.onSelect,
			})
		end
		if isLoadingMore then
			children2.LoadingMore = React.createElement(Skeleton, {
				LayoutOrder = #content.items + 1,
				radius = Radius.Medium,
				Size = UDim2.new(1, 0, 0, 64),
			})

			children2.LoadingMoreSpacer = React.createElement(View, {
				LayoutOrder = #content.items + 2,
				Size = UDim2.new(1, 0, 0, tokens.Padding.Large),
			})
		end
		children = children2
	else
		children = nil
	end

	return React.createElement(ScrollView, {
		LayoutOrder = props.LayoutOrder,
		flexItem = { FlexMode = Enum.UIFlexMode.Shrink },
		layout = {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			Padding = UDim.new(0, if content.status == "loading" then tokens.Gap.Small else tokens.Gap.XXSmall),
			SortOrder = Enum.SortOrder.LayoutOrder,
		},
		scroll = {
			AutomaticCanvasSize = Enum.AutomaticSize.Y,

			CanvasSize = if onLoadMore ~= nil then UDim2.new() else nil,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			scrollBarVisibility = ScrollBarVisibility.None,
		},
		tag = "col align-x-left align-y-top size-full",
		scrollingFrameRef = ref,
		onCanvasPositionChanged = if onLoadMore ~= nil then callback else nil,
		onAbsoluteCanvasSizeChanged = if onLoadMore ~= nil then callback else nil,
		onAbsoluteWindowSizeChanged = if onLoadMore ~= nil then callback else nil,
	}, children)
end

return MusicPickerList