local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact08 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact08
local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")

local ComposedRecyclableView = require(ViewRecyclerReact.ReactAdapter.Private.ComposedRecyclableView)
local React = require(ViewRecyclerReact.Parent.React)
local RecyclableViewRegistry = require(ViewRecyclerReact.ReactAdapter.Private.RecyclableViewRegistry)
local Signals = require(ViewRecyclerReact.Parent.Signals)
local selectViewType = require(ViewRecyclerReact.ReactAdapter.Private.selectViewType)

local function RecyclableViewSwitch(props)
	local selected = props.selected
	local views = props.views

	if FFlagViewRecyclerReact084 then
		local viewType = React.useMemo(function()
			for k, view in views do
				assert(
					RecyclableViewRegistry.isRegistered(view),
					`RecyclableViewSwitch: views.{k} is not a Recyclable view type`
				)
			end

			return selectViewType(selected, function(key: string?)
				return if key ~= nil then views[key] else nil
			end)
		end, { selected, views })

		return React.createElement(ComposedRecyclableView, {
			viewType = viewType,
			itemSignal = props.itemSignal,
		})
	end

	if FFlagViewRecyclerReact08 then
		local viewType = React.useMemo(function()
			for k, view in views do
				assert(
					RecyclableViewRegistry.isRegistered(view),
					`RecyclableViewSwitch: views.{k} is not a Recyclable view type`
				)
			end

			return selectViewType(selected, function(key: string?)
				return if key ~= nil then views[key] else nil
			end)
		end, { selected, views })

		return React.createElement(ComposedRecyclableView, {
			viewType = viewType,
			itemSignal = props.itemSignal,
		})
	end
	local actives = React.useMemo(function()
		local result = {}
		for k, view in views do
			assert(
				RecyclableViewRegistry.isRegistered(view),
				`RecyclableViewSwitch: views.{k} is not a Recyclable view type`
			)

			if type(selected) == "function" then
				result[k] = Signals.createComputed(function(p)
					return selected(p) == k
				end)
			else
				result[k] = selected == k
			end
		end
		return result
	end, { selected, views })

	local children = {}
	for k, view in views do
		children[k] = React.createElement(view, {
			active = actives[k],
			itemSignal = props.itemSignal,
		})
	end
	return React.createElement(React.Fragment, nil, children)
end

return RecyclableViewSwitch