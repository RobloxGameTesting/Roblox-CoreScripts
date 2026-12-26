-- 27 of 27 functions are the same as in VirtualizedList 1.6.3 (jsdotlua/virtualized-list-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent
local Packages = srcWorkspace.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array

local Object = LuauPolyfill.Object

local Platform = { OS = "roblox" }
local deepDiffer = require(srcWorkspace.Utilities.differ.deepDiffer)
local React = require(Packages.React)

local VirtualizedList = require(srcWorkspace.Lists.VirtualizedList)

local View = require(srcWorkspace.Components.View.View)

local StyleSheet = require(srcWorkspace.StyleSheet.StyleSheet)
local invariant = require(srcWorkspace.jsUtils.invariant)

local scrollViewWorkspace = srcWorkspace.Components.ScrollView

local ScrollView = require(scrollViewWorkspace.ScrollView)

local ScrollViewNativeComponent = require(scrollViewWorkspace.ScrollViewNativeComponent)

local ViewabilityHelperModule = require(srcWorkspace.Lists.ViewabilityHelper)

local VirtualizedListModule = require(srcWorkspace.Lists.VirtualizedList)

local defaultKeyExtractor = require(script.Parent.VirtualizeUtils).keyExtractor

local function removeClippedSubviewsOrDefault(flag: boolean?): boolean?
	return flag ~= nil and flag
end

local function numColumnsOrDefault(numColumns: number?): number? -- 7 equivalent calls inferred from this helper
	return if numColumns ~= nil then numColumns else 1
end

local FlatList = React.PureComponent:extend("FlatList")

function FlatList:init(props)
	self._virtualizedListPairs = {}
	function self._captureRef(listRef)
		self._listRef = listRef
	end

	function self._getItem(data, index: number)
		local numColumns = numColumnsOrDefault(self.props.numColumns) -- inferred equivalent call
		if numColumns > 1 then
			local ret = {}
			for kk = 1, numColumns do
				local item = data[(index - 1) * numColumns + kk]
				if item ~= nil then
					table.insert(ret, item)
				end
			end
			return ret
		end
		return data[index]
	end

	function self._getItemCount(data)
		if data ~= nil then
			local numColumns = numColumnsOrDefault(self.props.numColumns) -- inferred equivalent call

			return if numColumns > 1 then math.ceil(#data / numColumns) else #data
		end
		return 0
	end

	function self._keyExtractor(items, index: number)
		local numColumns = numColumnsOrDefault(self.props.numColumns) -- inferred equivalent call
		local keyExtractor = if self.props.keyExtractor ~= nil then self.props.keyExtractor else defaultKeyExtractor
		if numColumns > 1 then
			if Array.isArray(items) then
				return Array.join(
					Array.map(items, function(item, kk)
						return keyExtractor(
							item,
							(index - 1) * numColumns + kk
						)
					end),
					":"
				)
			end
			invariant(
				Array.isArray(items),
				"FlatList: Encountered internal consistency error, expected each item to consist of an array with 1-%s columns; instead, received a single item.",
				numColumns
			)
			return nil
		end

		return keyExtractor(items, index)
	end

	function self._renderer()
		local ListItemComponent = self.props.ListItemComponent
		local renderItem = self.props.renderItem
		local columnWrapperStyle = self.props.columnWrapperStyle

		local numColumns = numColumnsOrDefault(self.props.numColumns) -- inferred equivalent call
		local virtualizedListRenderKey = ListItemComponent and "ListItemComponent" or "renderItem"

		local function renderer(props) -- 1 equivalent call inferred from this helper
			if ListItemComponent then
				return React.createElement(ListItemComponent, props)
			elseif renderItem then
				return renderItem(props)
			end
			return nil
		end

		return {
			[virtualizedListRenderKey] = function(info)
				if numColumns > 1 then
					local UIListLayout = React.createElement("UIListLayout", {
						key = self.props.horizontal and "UIListVerticalLayout" or "UIListHorizontalLayout",
						Name = self.props.horizontal and "UIListVerticalLayout" or "UIListHorizontalLayout",
						FillDirection =
							if self.props.horizontal then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
					})

					local item, index = info.item, info.index

					invariant(Array.isArray(item), "Expected array of items with numColumns > 1")
					return React.createElement(
						View,
						{ style = StyleSheet.compose(columnWrapperStyle) },
						Array.concat(
							{ UIListLayout },
							Array.map(item, function(it, kk)
								local element = renderer({ -- inferred equivalent call
									item = Object.assign({}, it, { LayoutOrder = kk }),
									index = (index - 1) * numColumns + kk,
									separators = info.separators,
								})
								if element ~= nil then
									return (React.createElement(React.Fragment, { key = kk }, element))
								end
								return nil
							end)
						)
					)
				end
				return renderer(info)
			end,
		}
	end

	self:_checkProps(self.props)
	if self.props.viewabilityConfigCallbackPairs then
		self._virtualizedListPairs = Array.map(self.props.viewabilityConfigCallbackPairs, function(pair)
			return {
				viewabilityConfig = pair.viewabilityConfig,
				onViewableItemsChanged = self:_createOnViewableItemsChanged(pair.onViewableItemsChanged),
			}
		end)
	elseif self.props.onViewableItemsChanged then
		table.insert(self._virtualizedListPairs, {
			viewabilityConfig = self.props.viewabilityConfig,
			onViewableItemsChanged = self:_createOnViewableItemsChanged(self.props.onViewableItemsChanged),
		})
	end
end

function FlatList:scrollToEnd(params)
	if self._listRef then
		self._listRef:scrollToEnd(params)
	end
end

function FlatList:scrollToIndex(params)
	if self._listRef then
		self._listRef:scrollToIndex(params)
	end
end

function FlatList:scrollToItem(params)
	if self._listRef then
		self._listRef:scrollToItem(params)
	end
end

function FlatList:scrollToOffset(params)
	if self._listRef then
		self._listRef:scrollToOffset(params)
	end
end

function FlatList:recordInteraction()
	if self._listRef then
		self._listRef:recordInteraction()
	end
end

function FlatList:flashScrollIndicators()
	if self._listRef then
		self._listRef:flashScrollIndicators()
	end
end

function FlatList:getScrollResponder()
	if self._listRef then
		return self._listRef:getScrollResponder()
	end
end

function FlatList:getNativeScrollRef()
	if self._listRef then
		return self._listRef:getScrollRef()
	end
end
function FlatList:getScrollableNode()
	if self._listRef then
		return self._listRef:getScrollableNode()
	end
end
function FlatList:setNativeProps(props)
	if self._listRef then
		self._listRef:setNativeProps(props)
	end
end
function FlatList:componentDidUpdate(prevProps)
	invariant(
		prevProps.numColumns == self.props.numColumns,
		"Changing numColumns on the fly is not supported. Change the key prop on FlatList when changing the number of columns to force a fresh render of the component."
	)

	invariant(
		prevProps.onViewableItemsChanged == self.props.onViewableItemsChanged,
		"Changing onViewableItemsChanged on the fly is not supported"
	)
	invariant(
		not deepDiffer(prevProps.viewabilityConfig, self.props.viewabilityConfig),
		"Changing viewabilityConfig on the fly is not supported"
	)

	invariant(
		prevProps.viewabilityConfigCallbackPairs == self.props.viewabilityConfigCallbackPairs,
		"Changing viewabilityConfigCallbackPairs on the fly is not supported"
	)

	self:_checkProps(self.props)
end
function FlatList:_checkProps(props)
	local getItem = props.getItem
	local getItemCount = props.getItemCount
	local horizontal = props.horizontal
	local columnWrapperStyle = props.columnWrapperStyle
	local onViewableItemsChanged = props.onViewableItemsChanged
	local viewabilityConfigCallbackPairs = props.viewabilityConfigCallbackPairs
	local numColumns = numColumnsOrDefault(self.props.numColumns) -- inferred equivalent call
	invariant(not getItem and not getItemCount, "FlatList does not support custom data formats.")
	if numColumns > 1 then
		invariant(not horizontal, "numColumns does not support horizontal.")
	else
		invariant(not columnWrapperStyle, "columnWrapperStyle not supported for single column lists")
	end
	invariant(
		not (onViewableItemsChanged and viewabilityConfigCallbackPairs),
		"FlatList does not support setting both onViewableItemsChanged and viewabilityConfigCallbackPairs."
	)
end
function FlatList:_pushMultiColumnViewable(arr, v)
	local numColumns = numColumnsOrDefault(self.props.numColumns) -- inferred equivalent call
	local keyExtractor = if self.props.keyExtractor ~= nil then self.props.keyExtractor else defaultKeyExtractor
	Array.forEach(v.item, function(item, ii)
		invariant(v.index ~= nil, "Missing index!")
		local index = (v.index - 1) * numColumns + ii
		table.insert(arr, Object.assign({}, v, { item = item, key = keyExtractor(item, index), index = index }))
	end)
end
function FlatList:_createOnViewableItemsChanged(onViewableItemsChanged)
	return function(info)
		local numColumns = numColumnsOrDefault(self.props.numColumns) -- inferred equivalent call
		if onViewableItemsChanged ~= nil then
			if numColumns > 1 then
				local changed = {}
				local viewableItems = {}
				Array.forEach(info.viewableItems, function(viewableItem)
					return self:_pushMultiColumnViewable(viewableItems, viewableItem)
				end)
				Array.forEach(info.changed, function(v)
					return self:_pushMultiColumnViewable(changed, v)
				end)

				onViewableItemsChanged({ viewableItems = viewableItems, changed = changed })
			else
				onViewableItemsChanged(info)
			end
		end
	end
end
function FlatList:render()
	local ref = self.props

	local _numColumns = ref.numColumns
	local _columnWrapperStyle = ref.columnWrapperStyle
	local removeClippedSubviews = ref.removeClippedSubviews
	local restProps = Object.assign({}, ref, {
		numColumns = Object.None,
		columnWrapperStyle = Object.None,
		removeClippedSubviews = Object.None,
	})
	return React.createElement(
		VirtualizedList,
		Object.assign({}, restProps, {
			getItem = self._getItem,
			getItemCount = self._getItemCount,
			keyExtractor = self._keyExtractor,
			ref = self._captureRef,
			viewabilityConfigCallbackPairs = self._virtualizedListPairs,
			removeClippedSubviews =
				if removeClippedSubviews ~= nil then removeClippedSubviews else Platform.OS == "android",
		}, self._renderer())
	)
end

return FlatList