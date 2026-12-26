local Package = script.Parent.Parent
local parent = Package.Parent

local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)

local GridView = UIBlox.App.Grid.GridView

local ScrollBarVisibility = Foundation.Enums.ScrollBarVisibility
local ScrollView = Foundation.ScrollView
local View = Foundation.View

local MenuButton = require(Package.Components.MenuButton)
local Types = require(Package.Types)
local useScreenSize = require(Package.Hooks.useScreenSize)

local function getItemsPerRow(x: number): number -- 2 equivalent calls inferred from this helper
	return math.clamp(math.floor(x / 120), 1, 4)
end

local function getGalleryItemSize(value: number, x: number): Vector2
	local itemsPerRow = getItemsPerRow(x) -- inferred equivalent call
	x -= 4 * (itemsPerRow - 1)

	local min = math.min(x / itemsPerRow, x)
	local product = min * value

	return Vector2.new(math.floor(min), math.floor(product))
end

local function getItemsPerPage(y: number, x: number, galleryItemSize: Vector2): number -- 1 equivalent call inferred from this helper
	if y <= 0 then
		return 0
	end

	local v = math.floor(y / galleryItemSize.Y)
	if y < galleryItemSize.Y * v + (v - 1) * 4 then
		v -= 1
	end
	local itemsPerRow = getItemsPerRow(x) -- inferred equivalent call
	return math.max(v * itemsPerRow, 8)
end

local function CaptureGridView(props)
	local state, setState = React.useState(Vector2.new(0, 0))
	local state2, setState2 = React.useState(0)
	local screenSize = useScreenSize()

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize)
	end, {})

	local flag = state.X > 0 and state.Y > 0
	local v = props.shouldShowShowMoreButton and state2 < #props.captures
	local value = screenSize.Y / screenSize.X

	value = math.clamp(value, 3 / 7, 1)

	local y = state.Y - 12 - 40 - 36
	local x = state.X - 12 - 8

	local galleryItemSize = React.useMemo(function()
		return getGalleryItemSize(value, x)
	end, { value, x })

	local itemsPerPage = React.useMemo(function()
		return getItemsPerPage(y, x, galleryItemSize) -- inferred equivalent call
	end, { y, x, galleryItemSize })

	React.useEffect(function()
		if state2 < itemsPerPage then
			setState2(itemsPerPage)
		end
	end, { state, itemsPerPage, state2 })

	local onActivated = React.useCallback(function()
		setState2(state2 + itemsPerPage)
	end, { state2, itemsPerPage })

	local items = React.useMemo(function()
		if v then
			local min = math.min(#props.captures, state2)
			return Dash.slice(props.captures, 1, min)
		end
		return props.captures
	end, { props.captures, v, state2 })

	return React.createElement(View, {
		BorderSizePixel = 0,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		Position = if props.position then props.position else UDim2.fromOffset(0, 0),
		Size = if props.size then props.size else UDim2.fromScale(1, 1),
		tag = "bg-surface-0",
	}, {
		CaptureGridViewContainer = React.createElement(
			View,
			{ tag = "bg-action-subtle size-full gap-xsmall col align-x-center align-y-top shrink" },
			{
				Header = props.header,
				ScrollView = React.createElement(ScrollView, {
					BorderSizePixel = 0,
					LayoutOrder = if props.layoutOrder then props.layoutOrder else 1,
					scroll = {
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
						CanvasSize = UDim2.fromScale(1, 0),
						ScrollingDirection = Enum.ScrollingDirection.Y,
						scrollBarVisibility = ScrollBarVisibility.Auto,
					},
					tag = "auto-y size-full-0 gap-xsmall col align-x-center align-y-top shrink padding-x-xsmall",
				}, {
					GridView = if flag
						then React.createElement(GridView, {
							itemPadding = Vector2.new(4, 4),
							items = items,
							itemSize = galleryItemSize,
							LayoutOrder = 1,
							renderItem = props.renderItem,
						})
						else nil,

					ShowMore = if v
						then React.createElement(MenuButton, {
							buttonHeight = 40,
							LayoutOrder = 2,
							onActivated = onActivated,
							text = "Show More",
						})
						else nil,
				}),
			}
		),
	})
end

return CaptureGridView