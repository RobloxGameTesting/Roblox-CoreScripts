local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")

local ViewRecycler = require(ViewRecyclerReact.Parent.ViewRecycler)
local Axis = ViewRecycler.Axis
local ItemHooks = require(ViewRecyclerReact.ReactAdapter.ItemHooks)
local React = require(ViewRecyclerReact.Parent.React)
local RecyclableViewReadiness = require(ViewRecyclerReact.ReactAdapter.RecyclableViewReadiness)
local SignalsReact = require(ViewRecyclerReact.Parent.SignalsReact)
local VirtualList = require(ViewRecyclerReact.ReactAdapter.VirtualList)
local createRecyclableView = require(ViewRecyclerReact.ReactAdapter.createRecyclableView)

local createElement = React.createElement

local function createItemViewType(data)
	local component = data.component
	return createRecyclableView(function(p)
		local recyclingAssignment = ItemHooks.useRecyclingAssignment()
		local current = SignalsReact.useSignalState(recyclingAssignment)
		local current2 = SignalsReact.useSignalState(ItemHooks.useRecyclingIndex())
		local ref = React.useRef(nil)
		local ref2 = React.useRef(nil)
		if current ~= nil then
			ref.current = current
		end
		if current2 ~= nil then
			ref2.current = current2
		end
		local refCurrent = ref.current
		local current3 = ref2.current
		if refCurrent == nil or current3 == nil then
			return nil
		end
		return createElement(component, {
			item = refCurrent.value,
			index = current3,
			pending = p.pending,
		})
	end, {
		readiness = data.readiness or RecyclableViewReadiness.ReadyOnCommit,
		hideWhilePending = data.hideWhilePending,
	})
end

local function create(p)
	return function(data)
		assert(type(data) == "table", "createVirtualList: definition must be a table")
		local itemType

		if data.itemComponent ~= nil then
			assert(type(data.itemComponent) == "function", "createVirtualList: itemComponent must be a React component")

			assert(data.itemComponents == nil, "createVirtualList: choose one definition form")
			itemType = createItemViewType({
				component = data.itemComponent,
				readiness = data.readiness,
				hideWhilePending = data.hideWhilePending,
			})
		else
			local itemComponents = data.itemComponents
			local getItemComponent = data.getItemComponent
			assert(
				type(itemComponents) == "table" and #itemComponents > 0,
				"createVirtualList: itemComponents must be a non-empty array"
			)

			assert(type(getItemComponent) == "function", "createVirtualList: getItemComponent must be a function")
			local itemViewTypes = {}
			for _, itemComponent in itemComponents do
				local component = itemComponent.component
				assert(type(component) == "function", "createVirtualList: component must be a React component")
				assert(itemViewTypes[component] == nil, "createVirtualList: each component may be declared only once")

				itemViewTypes[component] = createItemViewType(itemComponent)
			end
			itemType = function(a, b)
				local itemComponent = getItemComponent(a, b)
				local itemViewType = itemViewTypes[itemComponent]
				assert(itemViewType ~= nil, "createVirtualList: getItemComponent returned an undeclared component")
				return itemViewType
			end
		end

		local function SpecializedVirtualList(props)
			assert(
				props.pinnedStartItem == nil and props.pinnedEndItem == nil,
				"createVirtualList: pinned Items require VirtualList"
			)

			local clone = table.clone(props)
			clone.axis = props.axis or Axis.Y
			clone.itemType = itemType
			return createElement(p, clone)
		end

		return SpecializedVirtualList
	end
end

return { create = create }