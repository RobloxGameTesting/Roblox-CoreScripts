local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local SignalsReact = require(parent.SignalsReact)
local SduiCompat = require(parent.SduiCompat)

local CollectionViews = require(parent.CollectionViews)
local useCollectionLayout = CollectionViews.useCollectionLayout
local calculateItemWidth = CollectionViews.calculateItemWidth

local SduiSharedContent = require(parent.SduiSharedContent)
local SduiPlaceholder = SduiSharedContent.SduiPlaceholder

local usePreferredTextSizeLineBudget = require(parent.SduiSharedUtilities).usePreferredTextSizeLineBudget

local SharedFlags = require(parent.SharedFlags)
local FIntLuaAppSduiCarouselPlaceholderHeaderHeightPx = SharedFlags.FIntLuaAppSduiCarouselPlaceholderHeaderHeightPx
local FFlagSduiCollectionCarouselPlaceholderItem = SharedFlags.FFlagSduiCollectionCarouselPlaceholderItem
local FFlagSduiPreferredTextSizeLineBudgets = SharedFlags.FFlagSduiPreferredTextSizeLineBudgets

local defineFastInt = game:DefineFastInt("LuaAppSduiCarouselPlaceholderHeaderMinWidthPct", 30)

local defineFastInt2 = game:DefineFastInt("LuaAppSduiCarouselPlaceholderHeaderMaxWidthPct", 60)

local udim = UDim.new(1, 72)

local function SduiCollectionCarouselItemPlaceholderRow(props)
	local size = React.useMemo(function()
		return props.itemSizeBinding:map(function(vector: Vector2)
			return UDim2.new(0, vector.X, 0, vector.Y)
		end)
	end, { props.itemSizeBinding })

	local children = {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, props.gutter),
		}),
	}

	local count = if props.carouselPeek > 0 then props.itemsPerRow + 1 else props.itemsPerRow

	for i = 1, count do
		children[`Item{i}`] = React.createElement("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = i,
			Size = size,
		}, {
			ItemPlaceholder = React.cloneElement(props.itemPlaceholderComponent, {
				transparencyBinding = props.transparencyBinding,
			}),
		})
	end

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = props.layoutOrder,
		Size = props.rowSizeBinding,
	}, children)
end

local function SduiCollectionCarouselPlaceholder(props)
	local tokens = useTokens()
	local scale = tokens.Config.UI.Scale
	local preferredTextSizeLineBudget
	if FFlagSduiPreferredTextSizeLineBudgets then
		preferredTextSizeLineBudget = usePreferredTextSizeLineBudget(props.preferredTextSizeLineCount)
	end

	local collectionLayout = useCollectionLayout(props.collectionItemSize)

	local signalBinding = SignalsReact.useSignalBinding(collectionLayout.getContainerWidth)

	local itemHeightFromWidth = props.itemHeightFromWidth or udim
	local itemSizeBinding
	local result

	if FFlagSduiCollectionCarouselPlaceholderItem then
		itemSizeBinding = React.useMemo(
			function()
				return signalBinding:map(function(value: number): Vector2
					local x = calculateItemWidth(
						collectionLayout.itemsPerRow,
						collectionLayout.gutter,
						collectionLayout.margin,
						value,
						0,
						collectionLayout.carouselPeek
					)
					local sum = x * itemHeightFromWidth.Scale
						+ itemHeightFromWidth.Offset * scale
						+ (preferredTextSizeLineBudget or 0)

					return Vector2.new(x, math.max(sum, 0))
				end)
			end,
			{
				signalBinding,
				collectionLayout.itemsPerRow,
				collectionLayout.gutter,
				collectionLayout.margin,
				collectionLayout.carouselPeek,
				itemHeightFromWidth,
				scale,
				if FFlagSduiPreferredTextSizeLineBudgets then preferredTextSizeLineBudget else nil,
			}
		)

		result = React.useMemo(function()
			return itemSizeBinding:map(function(vector2: Vector2)
				return UDim2.new(1, 0, 0, vector2.Y)
			end)
		end, { itemSizeBinding })
	else
		result = React.useMemo(
			function()
				return signalBinding:map(function(value: number): UDim2
					local itemWidth = calculateItemWidth(
						collectionLayout.itemsPerRow,
						collectionLayout.gutter,
						collectionLayout.margin,
						value,
						0,
						collectionLayout.carouselPeek
					)
					local sum = itemWidth * itemHeightFromWidth.Scale
						+ itemHeightFromWidth.Offset * scale
						+ (preferredTextSizeLineBudget or 0)
					return UDim2.new(1, 0, 0, math.max(sum, 0))
				end)
			end,
			{
				signalBinding,
				collectionLayout.itemsPerRow,
				collectionLayout.gutter,
				collectionLayout.margin,
				collectionLayout.carouselPeek,
				itemHeightFromWidth,
				scale,
				if FFlagSduiPreferredTextSizeLineBudgets then preferredTextSizeLineBudget else nil,
			}
		)
	end

	local medium
	if FFlagSduiCollectionCarouselPlaceholderItem and props.hideHeader then
		medium = 0
	else
		medium = tokens.Padding.Medium
	end

	local xScale = React.useMemo(function()
		local v = defineFastInt / 100
		local v2 = defineFastInt2 / 100
		return v + math.random() * (v2 - v)
	end, {})

	return React.createElement("Frame", {
		AnchorPoint = props.anchorPoint,
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder,
		Position = props.position,
		Size = UDim2.fromScale(1, 0),
		ZIndex = props.zIndex,
		[React.Tag] = if props.testId then `data-testid={props.testId}` else nil,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, medium),
		}),
		Header = if FFlagSduiCollectionCarouselPlaceholderItem and props.hideHeader
			then nil
			else React.createElement(SduiPlaceholder, {
				backgroundStyle = props.backgroundStyle,
				cornerRadius = props.cornerRadius,
				layoutOrder = 1,
				size = UDim2.new(xScale, 0, 0, FIntLuaAppSduiCarouselPlaceholderHeaderHeightPx * scale),
				transparencyBinding = props.transparencyBinding,
			}),
		Row = if FFlagSduiCollectionCarouselPlaceholderItem and props.itemPlaceholderComponent
			then React.createElement(SduiCollectionCarouselItemPlaceholderRow, {
				carouselPeek = collectionLayout.carouselPeek,
				gutter = collectionLayout.gutter,
				itemPlaceholderComponent = props.itemPlaceholderComponent,
				itemSizeBinding = itemSizeBinding,
				itemsPerRow = collectionLayout.itemsPerRow,
				layoutOrder = 2,
				rowSizeBinding = result,
				transparencyBinding = props.transparencyBinding,
			})
			else React.createElement(SduiPlaceholder, {
				backgroundStyle = props.backgroundStyle,
				cornerRadius = props.cornerRadius,
				layoutOrder = 2,
				size = result,
				transparencyBinding = props.transparencyBinding,
			}),
	})
end

return React.memo(SduiCollectionCarouselPlaceholder)