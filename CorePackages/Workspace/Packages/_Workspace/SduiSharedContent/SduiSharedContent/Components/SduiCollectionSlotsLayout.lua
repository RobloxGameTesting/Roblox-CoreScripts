local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local AppCommonLib = require(parent.AppCommonLib)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local CollectionViews = require(parent.CollectionViews)
local CollectionItemSize = CollectionViews.CollectionViewTypes.CollectionItemSize
local CollectionLayoutStoreContext = CollectionViews.CollectionLayoutStoreContext
local createColumnSpanCollectionLayoutStore = CollectionViews.createColumnSpanCollectionLayoutStore
local getMainCollectionLayoutStore = CollectionViews.getMainCollectionLayoutStore
local useCollectionLayout = CollectionViews.useCollectionLayout

local SduiCoreSystem = require(parent.SduiCoreSystem)

local getCollectionSlotsLayout = require(script.Parent.getCollectionSlotsLayout)

local function LayoutSlot(props)
	local v, fn = React.useMemo(function()
		return Signals.createSignal(0)
	end, {})
	local state, setState = React.useBinding(0)
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		fn(guiObject.AbsoluteSize.X)
		setState(guiObject.AbsoluteSize.Y)
	end, { fn })

	local getColumnFraction = props.getColumnFraction
	local value = React.useMemo(function()
		if getColumnFraction then
			return createColumnSpanCollectionLayoutStore(props.parentStore, getColumnFraction, v)
		end
		return props.parentStore
	end, { props.parentStore, getColumnFraction, v })

	local name = props.name
	local verticalOverflow = props.verticalOverflow
	local function getSlotLayout(byName) -- 6 equivalent calls inferred from this helper
		return byName[name]
	end

	local slot = React.createElement(View, {
		Position = props.layoutBinding:map(function(value)
			local position = getSlotLayout(value).position -- inferred equivalent call
			return if verticalOverflow then position + UDim2.fromOffset(0, verticalOverflow) else position
		end),
		Size = props.layoutBinding:map(function(value)
			return getSlotLayout(value).size -- inferred equivalent call
		end),
		tag = props.tag,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		testId = `--sdui-collection-slots-layout-{name}`,
	}, {
		Provider = React.createElement(CollectionLayoutStoreContext.Provider, { value = value }, props.children),
	})

	if verticalOverflow then
		return React.createElement(View, {
			Position = props.layoutBinding:map(function(value)
				return getSlotLayout(value).clipPosition -- inferred equivalent call
			end),
			Size = props.layoutBinding:map(function(value)
				return UDim2.fromScale(getSlotLayout(value).clipSize.X.Scale, 0) -- inferred equivalent call
			end),
			tag = "col auto-y",
			testId = `--sdui-collection-slots-layout-{name}-overflow`,
		}, {
			Box = React.createElement(View, {
				Size = state:map(function(yOffset: number)
					return UDim2.new(1, 0, 0, yOffset)
				end),
			}, {
				Clip = React.createElement(View, {
					Position = UDim2.fromOffset(0, -verticalOverflow),
					Size = state:map(function(value: number)
						return UDim2.new(1, 0, 0, value + 2 * verticalOverflow)
					end),
					tag = props.overflowClipTag,
					testId = `--sdui-collection-slots-layout-{name}-clip`,
				}, { Slot = slot }),
			}),
		})
	end

	return React.createElement(View, {
		Position = props.layoutBinding:map(function(value)
			return getSlotLayout(value).clipPosition -- inferred equivalent call
		end),
		Size = props.layoutBinding:map(function(value)
			return getSlotLayout(value).clipSize -- inferred equivalent call
		end),
		tag = props.clipTag,
		testId = `--sdui-collection-slots-layout-{name}-clip`,
	}, { Slot = slot })
end

local function cloneSlotElement(element, extraLocalProps) -- 3 equivalent calls inferred from this helper
	return if element then React.cloneElement(element, { extraLocalProps = extraLocalProps }) else nil
end

local function SduiCollectionSlotsLayout(props)
	local state, setState = React.useBinding(Vector2.zero)
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize)
	end, {})
	local ref = React.useCallback(function(guiObject)
		if guiObject then
			setState(guiObject.AbsoluteSize)
		end
	end, {})

	local v = if props.leadingCollectionItemSize and CollectionItemSize[props.leadingCollectionItemSize]
		then props.leadingCollectionItemSize
		else CollectionItemSize.Small
	local v2 = if props.trailingCollectionItemSize and CollectionItemSize[props.trailingCollectionItemSize]
		then props.trailingCollectionItemSize
		else CollectionItemSize.Small
	local collectionLayoutStore = React.useContext(CollectionLayoutStoreContext) or getMainCollectionLayoutStore(false)
	local collectionLayout = useCollectionLayout(v)
	local collectionLayout2 = useCollectionLayout(v2)
	local itemsPerRow = collectionLayout.itemsPerRow
	local itemsPerRow2 = collectionLayout2.itemsPerRow
	local gutter = collectionLayout.gutter
	local carouselPeek = collectionLayout.carouselPeek or 0
	local margin = collectionLayout.margin

	local hasLeading = props.leading ~= nil
	local hasTrailing = props.trailing ~= nil
	local leadingColumns = if hasLeading then math.floor(props.leadingColumns or 0) else 0
	local trailingColumns = if hasTrailing then math.floor(props.trailingColumns or 0) else 0
	local sum = leadingColumns / itemsPerRow + trailingColumns / itemsPerRow2
	local v3 = 1 / math.max(itemsPerRow, itemsPerRow2)

	local v4 = (hasLeading or hasTrailing)
		and (not hasLeading or leadingColumns >= 1)
		and (not hasTrailing or trailingColumns >= 1)
		and sum <= 1 - v3 + 1e-6

	local layoutBinding = state:map(function(vector2: Vector2)
		return getCollectionSlotsLayout(vector2.X, {
			leadingColumns = if v4 then leadingColumns else 0,
			leadingNumColumns = itemsPerRow,
			trailingColumns = if v4 then trailingColumns else 0,
			trailingNumColumns = itemsPerRow2,
			columnGap = gutter,
			sideMargin = 0,
			fractionalItemAmount = 0,
			carouselPeek = carouselPeek,
			bleed = margin,
			hoverOverflow = if props.enableHoverOverflow then gutter / 2 else 0,
		})
	end)

	local getColumnFraction = React.useCallback(function(p)
		return leadingColumns / collectionLayoutStore.getItemsPerRow[v](p)
	end, { collectionLayoutStore, v, leadingColumns })
	local getColumnFraction2 = React.useCallback(function(p)
		return trailingColumns / collectionLayoutStore.getItemsPerRow[v2](p)
	end, { collectionLayoutStore, v2, trailingColumns })
	local callback = React.useCallback(function(p)
		return 1 - getColumnFraction(p) - getColumnFraction2(p)
	end, { getColumnFraction, getColumnFraction2 })

	local result = React.useMemo(
		function()
			local function getExtraLocalProps(sideMargin: number?)
				return {
					appCompositionEnabled = true,
					scrollViewPositionChangedSignal = props.scrollViewPositionChangedSignal,
					verticalScrollingFrameRef = props.verticalScrollingFrameRef,
					startRow = props.startRow,
					numUpdatesToDelayImpressions = props.numUpdatesToDelayImpressions,
					index = props.index,
					selectionOrderBase = props.selectionOrderBase,
					sideMargin = sideMargin,
					pageSideMargin = if v4 then nil else props.pageSideMargin,
					shouldUseFrameBoundsForImpressions = if v4 then true else nil,
					respectClipAncestors = if v4 then true else nil,
				}
			end
			return {
				leading = if v4 then cloneSlotElement(props.leading, getExtraLocalProps(0)) else nil, -- inferred equivalent call
				content = cloneSlotElement(props.content, getExtraLocalProps(nil)), -- inferred equivalent call
				trailing = if v4 then cloneSlotElement(props.trailing, getExtraLocalProps(0)) else nil, -- inferred equivalent call
			}
		end,
		{
			props.leading,
			props.content,
			props.trailing,
			v4,
			props.scrollViewPositionChangedSignal,
			props.verticalScrollingFrameRef,
			props.startRow,
			props.numUpdatesToDelayImpressions,
			props.index,
			props.selectionOrderBase,
			props.pageSideMargin,
		}
	)

	local children = {
		Row = React.createElement(View, {
			tag = "size-full-0 auto-y",
			ref = ref,
			onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		}, {
			Leading = if v4 and leadingColumns > 0
				then React.createElement(LayoutSlot, {
					name = "leading",
					layoutBinding = layoutBinding,
					parentStore = collectionLayoutStore,
					getColumnFraction = getColumnFraction,
					clipTag = "clip",
					tag = "col align-y-center",
				}, { Item = result.leading })
				else nil,

			Content = React.createElement(LayoutSlot, {
				name = "content",
				layoutBinding = layoutBinding,
				parentStore = collectionLayoutStore,
				getColumnFraction = if v4 then callback else nil,
				clipTag = v4 and "auto-y clip" or "auto-y",
				overflowClipTag = v4 and "clip" or nil,
				tag = "col auto-y",
				verticalOverflow = if props.enableHoverOverflow then 500 else nil,
			}, { Item = result.content }),
			Trailing = if v4 and trailingColumns > 0
				then React.createElement(LayoutSlot, {
					name = "trailing",
					layoutBinding = layoutBinding,
					parentStore = collectionLayoutStore,
					getColumnFraction = getColumnFraction2,
					clipTag = "clip",
					tag = "col align-y-center",
				}, { Item = result.trailing })
				else nil,
		}),
	}

	return React.createElement(View, {
		tag = "col size-full-0 auto-y",
		LayoutOrder = props.layoutOrder,
		testId = props.testId or "--sdui-collection-slots-layout",
	}, children)
end

return React.memo(SduiCollectionSlotsLayout)