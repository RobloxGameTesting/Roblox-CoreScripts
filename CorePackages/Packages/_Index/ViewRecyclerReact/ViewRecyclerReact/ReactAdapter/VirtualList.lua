local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact08 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact08
local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")
local ViewRecycler = require(ViewRecyclerReact.Parent.ViewRecycler)
local ViewRecyclerRoblox = require(ViewRecyclerReact.Parent.ViewRecyclerRoblox)

local React = require(ViewRecyclerReact.Parent.React)
local RecyclableViewRegistry = require(ViewRecyclerReact.ReactAdapter.Private.RecyclableViewRegistry)

local RecyclingScopeContext = require(ViewRecyclerReact.ReactAdapter.Private.RecyclingScopeContext)
local RecyclingScope = require(ViewRecyclerReact.ReactAdapter.RecyclingScope)

local Signals = require(ViewRecyclerReact.Parent.Signals)

local VirtualListShell = require(ViewRecyclerReact.ReactAdapter.Private.VirtualListShell)

local createPinnedItem = require(ViewRecyclerReact.ReactAdapter.createPinnedItem)
local useReconciledDataSource = require(ViewRecyclerReact.ReactAdapter.Private.useReconciledDataSource)
local useVirtualList = require(ViewRecyclerReact.ReactAdapter.Private.useVirtualList)

local createElement = React.createElement

local function createVirtualList(p)
	local recyclingScope = RecyclingScope.create(p)

	local function VirtualListRenderer(props)
		local virtualList = useVirtualList(props)

		if props.scrollingFrame ~= nil then
			return nil
		end
		return createElement(VirtualListShell, virtualList)
	end

	local memo, DeclarativeVirtualList, DataSourceVirtualList
	if FFlagViewRecyclerReact084 then
		memo = React.memo(function(props)
			return createElement(recyclingScope, {
				maxPoolSize = props.maxPoolSize,
				diagnostics = props.diagnostics,
			}, {
				List = createElement(VirtualListRenderer, props),
			})
		end)
	else
		function DeclarativeVirtualList(props)
			local dataSource = useReconciledDataSource(props.data.items, props.data.getItemKey)
			local clone = table.clone(props)
			clone.data = nil
			clone.dataSource = dataSource
			return createElement(VirtualListRenderer, clone)
		end

		function DataSourceVirtualList(props)
			local clone = table.clone(props)
			clone.dataSource = props.data
			clone.data = nil
			return createElement(VirtualListRenderer, clone)
		end
	end

	local function VirtualList(itemType)
		local recyclingScope2
		if not FFlagViewRecyclerReact084 then
			recyclingScope2 = nil
			if not FFlagViewRecyclerReact08 then
				recyclingScope2 = React.useContext(RecyclingScopeContext)
			end
		end

		local data = itemType.data
		assert(data ~= nil, "VirtualList: `data` is required")
		assert(itemType.itemType ~= nil, "VirtualList: `itemType` is required")
		if not RecyclableViewRegistry.isRegistered(itemType.itemType) then
			assert(
				type(itemType.itemType) == "function",
				"VirtualList: `itemType` must be a Recyclable view type or selector"
			)

			local item
			if type(data.getItemCount) == "function" and data.getItemCount() > 0 then
				item = data.getItem(1)
			elseif type(data.items) == "table" then
				item = data.items[1]
			end

			if item ~= nil then
				assert(
					RecyclableViewRegistry.isRegistered(itemType.itemType(item, 1)),
					"VirtualList: `itemType` selector must return a Recyclable view type"
				)
			end
		end

		local isFunction, list
		if FFlagViewRecyclerReact084 then
			isFunction = type(data) == "table"
				and type(data.getItemCount) == "function"
				and type(data.getItem) == "function"
				and type(data.getItemKey) == "function"
				and type(data.subscribe) == "function"
		elseif
			type(data) == "table"
			and type(data.getItemCount) == "function"
			and type(data.getItem) == "function"
			and type(data.getItemKey) == "function"
			and type(data.subscribe) == "function"
		then
			list = createElement(DataSourceVirtualList, itemType)
		else
			assert(
				type(data) == "table" and type(data.items) == "table" and type(data.getItemKey) == "function",
				"VirtualList: `data` must be a DataSource or { items, getItemKey }"
			)

			list = createElement(DeclarativeVirtualList, itemType)
		end

		if not (if FFlagViewRecyclerReact084 then isFunction else FFlagViewRecyclerReact08) then
			if FFlagViewRecyclerReact084 then
				assert(
					type(data) == "table" and type(data.items) == "table" and type(data.getItemKey) == "function",
					"VirtualList: `data` must be a DataSource or { items, getItemKey }"
				)
			elseif recyclingScope2 ~= nil then
				assert(itemType.maxPoolSize == nil, "VirtualList: configure maxPoolSize on RecyclingScope")
				return list
			end
		end

		if FFlagViewRecyclerReact084 then
			local reconciledDataSource = useReconciledDataSource(
				if isFunction then nil else data.items,
				if isFunction then nil else data.getItemKey
			)

			local clone = table.clone(itemType)
			clone.data = nil
			clone.dataSource = if isFunction then data else reconciledDataSource
			return createElement(memo, clone)
		end
		return createElement(recyclingScope, {
			maxPoolSize = itemType.maxPoolSize,
			diagnostics = itemType.diagnostics,
		}, { List = list })
	end

	return VirtualList
end

return { create = createVirtualList }