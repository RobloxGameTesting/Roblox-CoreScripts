local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact084
local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")
local ViewRecycler = require(ViewRecyclerReact.Parent.ViewRecycler)
local Destination = require(script.Parent.Destination)
local Placement = require(script.Parent.Placement)
local RecyclableView = require(script.Parent.RecyclableView)
local RecyclableViewRegistry = require(script.Parent.RecyclableViewRegistry)

local vacantHosts
if FFlagViewRecyclerReact084 then
	vacantHosts = require(ViewRecyclerReact.Parent.ViewRecyclerRoblox).Internal.VacantHosts
end

local RectPlacement = {}

local count = 1

function RectPlacement.new(p, callback)
	local v = count
	count += 1
	local placement = Placement.new(p, {
		name = "RectPlacement",
		namespace = `rect:{v}`,
	})
	local rectPlacement = {}
	local destination

	local result, evacuate
	if FFlagViewRecyclerReact084 then
		result = vacantHosts.forScope(p)

		function evacuate()
			local currentDestination = destination
			if currentDestination ~= nil then
				result.evacuate(function(container)
					return container == currentDestination.container
				end)
			end
		end
	end

	return {
		sync = function(list)
			local current = callback().current
			assert(current ~= nil, "RectPlacement: cannot sync without a container")
			if destination == nil or destination.container ~= current then
				if destination ~= nil and placement.hasDestroyedView() then
					placement.releaseAll()
				end

				if FFlagViewRecyclerReact084 then
					evacuate()
				end
				destination = table.freeze({
					kind = Destination.Kind.Rect,
					rectPlacement = rectPlacement,
					container = current,
					vacantHosts = if FFlagViewRecyclerReact084 then result else nil,
				})
			end
			local list2 = table.create(#list)
			for k, item in list do
				assert(typeof(item.position) == "Vector2", "RectPlacement: slot position must be a Vector2")
				assert(typeof(item.size) == "Vector2", "RectPlacement: slot size must be a Vector2")
				list2[k] = {
					key = item.key,
					viewType = item.viewType,
					value = item.item,
					destination = destination,
					geometry = {
						position = item.position,
						size = item.size,
						zIndex = item.zIndex or 1,
					},
				}
			end
			placement.sync(list2)
		end,
		releaseAll = if FFlagViewRecyclerReact084
			then function()
				placement.releaseAll()
				evacuate()
			end
			else placement.releaseAll,
	}
end

return RectPlacement