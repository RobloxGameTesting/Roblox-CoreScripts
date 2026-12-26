local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact08 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact08
local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")
local ViewRecycler = require(ViewRecyclerReact.Parent.ViewRecycler)
local ViewRecyclerRoblox = require(ViewRecyclerReact.Parent.ViewRecyclerRoblox)

local Axis = ViewRecycler.Axis
local React = require(ViewRecyclerReact.Parent.React)
local RecyclingScope = require(ViewRecyclerReact.ReactAdapter.RecyclingScope)

local RecyclingScopeContext = require(ViewRecyclerReact.ReactAdapter.Private.RecyclingScopeContext)
local RecyclingViewportContext = require(ViewRecyclerReact.ReactAdapter.Private.RecyclingViewportContext)

local createElement = React.createElement
local shallowTable = ViewRecycler.Adapter._Private.ShallowTable
local list = table.freeze({ "axis", "activationMargin", "retentionMargin" })

local function assignRef(scrollingFrameRef, current) -- 1 equivalent call inferred from this helper
	if scrollingFrameRef == nil then
		return
	end
	if type(scrollingFrameRef) == "function" then
		scrollingFrameRef(current)
	else
		scrollingFrameRef.current = current
	end
end

local function createRecyclingViewport(p)
	local recyclingScope = RecyclingScope.create(p)

	local function RecyclingViewport(props)
		local recyclingScope2
		if not FFlagViewRecyclerReact084 then
			recyclingScope2 = nil
			if not FFlagViewRecyclerReact08 then
				recyclingScope2 = React.useContext(RecyclingScopeContext)
			end
		end
		local result = React.useState(function()
			return {
				axis = props.axis,
				activationMargin = props.activationMargin,
				retentionMargin = props.retentionMargin,
			}
		end)
		assert(
			shallowTable.containsEqual(props, result, list),
			"RecyclingViewport: axis and margins cannot change during its lifetime"
		)

		local result2 = React.useState(function()
			return ViewRecyclerRoblox.ViewportCoordinator.new(result)
		end)
		local value = React.useState(function()
			return { register = result2.register }
		end)
		local scrollingFrameRef = props.scrollingFrameRef
		local ref = React.useCallback(function(viewport)
			result2.setViewport(viewport)
			assignRef(scrollingFrameRef, viewport) -- inferred equivalent call
		end, { result2, scrollingFrameRef })

		React.useEffect(function()
			return function()
				result2.destroy()
			end
		end, { result2 })

		local scrollingFrameProps = {
			Size = UDim2.fromScale(1, 1),
			ScrollingDirection = if props.axis == Axis.X then Enum.ScrollingDirection.X else Enum.ScrollingDirection.Y,
			ref = ref,
		}
		if props.scrollingFrameProps ~= nil then
			for k, scrollingFrameProp in props.scrollingFrameProps do
				if scrollingFrameProps[k] ~= nil then
					error(`RecyclingViewport: {tostring(k)} is already used by ViewRecycler`)
				end
				scrollingFrameProps[k] = scrollingFrameProp
			end
		end

		local viewport = createElement(RecyclingViewportContext.Provider, { value = value }, {
			Viewport = createElement("ScrollingFrame", scrollingFrameProps, props.children),
		})

		if not FFlagViewRecyclerReact084 and not FFlagViewRecyclerReact08 and recyclingScope2 ~= nil then
			assert(
				props.maxPoolSize == nil and props.diagnostics == nil,
				"RecyclingViewport: configure recycling options on the ancestor RecyclingScope"
			)

			return viewport
		end

		return createElement(recyclingScope, {
			maxPoolSize = props.maxPoolSize,
			diagnostics = props.diagnostics,
		}, { Viewport = viewport })
	end

	return RecyclingViewport
end

return { create = createRecyclingViewport }