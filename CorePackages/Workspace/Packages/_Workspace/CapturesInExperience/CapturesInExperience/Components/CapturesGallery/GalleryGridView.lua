local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local Dash = require(parent.Dash)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local UIBlox = require(parent.UIBlox)

local useEffectOnce = RoactUtils.Hooks.useEffectOnce
local useScreenSize = RobloxAppHooks.useScreenSize

local GridView = UIBlox.App.Grid.GridView

local GalleryActionContainer = require(Package.Components.CapturesGallery.GalleryActionContainer)
local GalleryItem = require(Package.Components.CapturesGallery.GalleryItem)
local ShowMoreButton = require(Package.Components.Common.ShowMoreButton)
local Types = require(Package.Types)

local function getItemsPerRow(x: number): number -- 2 equivalent calls inferred from this helper
	return math.clamp(math.floor(x / 120), 1, 4)
end

local function getGalleryItemSize(value: number, x: number): Vector2 -- 2 equivalent calls inferred from this helper
	local itemsPerRow = getItemsPerRow(x) -- inferred equivalent call
	x -= 4 * (itemsPerRow - 1)

	local min = math.min(x / itemsPerRow, x)
	local product = min * value

	return Vector2.new(math.floor(min), math.floor(product))
end

local function getItemsPerPage(y: number, x: number, galleryItemSize: Vector2): number -- 2 equivalent calls inferred from this helper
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

local function renderGalleryItem(capture, captureIndex: number)
	return React.createElement(GalleryItem, {
		capture = capture,
		captureIndex = captureIndex,
	})
end

local function GalleryGridView(props)
	local state, setState = React.useState(Vector2.new(0, 0))
	local state2, setState2 = React.useState(0)
	local screenSize = useScreenSize()

	local flag = state2 < #props.captures
	local flag2 = state.X > 0 and state.Y > 0

	local callback = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize)
	end, {})

	local value = screenSize.Y / screenSize.X

	value = math.clamp(value, 3 / 7, 1)

	local y = state.Y - 12 - 40 - 36
	local x = state.X

	local galleryItemSize = getGalleryItemSize(value, x) -- inferred equivalent call
	local itemsPerPage = getItemsPerPage(y, x, galleryItemSize) -- inferred equivalent call
	if itemsPerPage < state2 then
		x -= 9
		galleryItemSize = getGalleryItemSize(value, x) -- inferred equivalent call
		itemsPerPage = getItemsPerPage(y, x, galleryItemSize) -- inferred equivalent call
	end

	useEffectOnce(function()
		setState2(itemsPerPage)
	end, itemsPerPage ~= 0)

	React.useEffect(function()
		if state2 < itemsPerPage then
			setState2(itemsPerPage)
		end
	end, { state })

	local onActivated = React.useCallback(function()
		setState2(state2 + itemsPerPage)
	end, { state2, itemsPerPage })

	local items = React.useMemo(function()
		local min = math.min(#props.captures, state2)
		return Dash.slice(props.captures, 1, min)
	end, { props.captures, state2 })

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
		Size = props.Size or UDim2.fromScale(1, 1),
		[React.Change.AbsoluteSize] = callback,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
		}),

		GalleryActionContainer = React.createElement(GalleryActionContainer, {
			isDisabled = false,
			itemCount = #props.captures,
			LayoutOrder = 1,
		}),

		ScrollingFrame = React.createElement("ScrollingFrame", {
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			CanvasSize = UDim2.fromScale(1, 0),
			LayoutOrder = 2,
			ScrollBarThickness = 1,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			Size = UDim2.new(1, 0, 1, -36),
		}, {
			UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				Padding = UDim.new(0, 12),
			}),

			GridView = flag2 and React.createElement(GridView, {
				itemPadding = Vector2.new(4, 4),
				items = items,
				itemSize = galleryItemSize,
				LayoutOrder = 1,
				renderItem = renderGalleryItem,
			}),

			ShowMoreButton = flag and React.createElement(ShowMoreButton, {
				LayoutOrder = 2,
				buttonHeight = 40,
				onActivated = onActivated,
			}),
		}),
	})
end

return GalleryGridView