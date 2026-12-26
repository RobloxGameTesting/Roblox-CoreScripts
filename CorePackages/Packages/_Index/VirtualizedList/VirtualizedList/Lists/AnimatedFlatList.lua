-- 1 of 2 functions is the same as in VirtualizedList 1.6.3 (jsdotlua/virtualized-list-lua, MIT) and takes its names from there; others: the main chunk

local parent = script.Parent.Parent
local parent2 = parent.Parent
local React = require(parent2.React)
local LuauPolyfill = require(parent2.LuauPolyfill)
local Object = LuauPolyfill.Object

local FlatList = require(script.Parent.FlatList)

local Hooks = require(script.Parent.Hooks)
local useFocusNavigationScrolling = Hooks.useFocusNavigationScrolling

local function AnimatedFlatList(props)
	local listRef = React.useRef(nil)
	local onSelectionChanged, onAnimationScrollFailed = useFocusNavigationScrolling({
		listRef = props.listRef or listRef,
		onSelectedIndexChanged = props.onSelectedIndexChanged,
		initialIndex = props.initialScrollIndex,
		cellRendererKey = props.cellRendererKey,
		viewOffset = props.viewOffset,
		animated = props.animated,
		data = props.data,
	})

	local flatListProps = Object.assign(table.clone(props), {
		viewOffset = Object.None,
		animated = Object.None,
		onSelectedIndexChanged = Object.None,
		ref = props.listRef or listRef,
		onScrollToIndexFailed = if props.getItemLayout then nil else onAnimationScrollFailed,
		onSelectionChanged = onSelectionChanged,
	})

	return React.createElement(FlatList, flatListProps)
end

return AnimatedFlatList