-- 6 of 6 functions are the same as in VirtualizedList 1.6.3 (jsdotlua/virtualized-list-lua, MIT) and take their names from there

local Packages = script.Parent.Parent.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local SafeFlags = require(Packages.SafeFlags)
local Object = LuauPolyfill.Object

local FFlagMemoizeVirtualizedListContext = SafeFlags.createGetFFlag("MemoizeVirtualizedListContext")()

local React = require(Packages.React)
local useMemo = React.useMemo
local useContext = React.useContext

local exports = {}

local VirtualizedListContext = React.createContext(nil)
exports.VirtualizedListContext = VirtualizedListContext

if _G.__DEV__ then
	VirtualizedListContext.displayName = "VirtualizedListContext"
end

function exports.VirtualizedListContextResetter(ref)
	local children = ref.children
	return React.createElement(
		VirtualizedListContext.Provider,
		{ value = nil },
		children
	)
end

function exports.VirtualizedListContextProvider(ref)
	local children, value = ref.children, ref.value

	local context = useMemo(
		function()
			return {
				cellKey = nil,
				getScrollMetrics = value.getScrollMetrics,
				horizontal = value.horizontal,
				getOutermostParentListRef = value.getOutermostParentListRef,
				getNestedChildState = value.getNestedChildState,
				registerAsNestedChild = value.registerAsNestedChild,
				unregisterAsNestedChild = value.unregisterAsNestedChild,
				debugInfo = {
					cellKey = value.debugInfo.cellKey,
					horizontal = value.debugInfo.horizontal,
					listKey = value.debugInfo.listKey,
					parent = value.debugInfo.parent,
				},
			}
		end,
		{
			value.getScrollMetrics,
			value.horizontal,
			value.getOutermostParentListRef,
			value.getNestedChildState,
			value.registerAsNestedChild,
			value.unregisterAsNestedChild,
			value.debugInfo.cellKey,
			value.debugInfo.horizontal,
			value.debugInfo.listKey,
			value.debugInfo.parent,
		}
	)
	return React.createElement(VirtualizedListContext.Provider, { value = context }, children)
end

function exports.VirtualizedListCellContextProvider(ref)
	local cellKey, children = ref.cellKey, ref.children
	local context = useContext(VirtualizedListContext)

	local memoizedContext = if FFlagMemoizeVirtualizedListContext
		then useMemo(function()
			return if context ~= nil then Object.assign(table.clone(context), { cellKey = cellKey }) else nil
		end, { context, cellKey })
		else nil

	return React.createElement(VirtualizedListContext.Provider, {
		value = if FFlagMemoizeVirtualizedListContext then memoizedContext
			elseif context == nil then nil
			else Object.assign(table.clone(context), { cellKey = cellKey }),
	}, children)
end

return exports