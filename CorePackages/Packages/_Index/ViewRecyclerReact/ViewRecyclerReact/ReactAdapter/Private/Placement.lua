local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")
local ViewRecycler = require(ViewRecyclerReact.Parent.ViewRecycler)
local Destination = require(script.Parent.Destination)
local RecyclableView = require(script.Parent.RecyclableView)
local RecyclableViewRegistry = require(script.Parent.RecyclableViewRegistry)
local SignalsExperimental = require(ViewRecyclerReact.Parent.SignalsExperimental)

local Placement = {}

function Placement.new(recyclingScope, p)
	local name = p.name
	local namespace = p.namespace
	local slotBinder = ViewRecycler.Adapter.createSlotBinder({
		recyclingScope = recyclingScope,
		name = name,
		prepareDesiredAssignment = function(data)
			return {
				key = data.assignmentKey or namespace .. ":" .. data.key,
				value = data.value,
			}
		end,
	})
	local valuesByKey = {}
	local flag = false
	local flag2 = false
	local flag3 = false

	local function publish(departed, list)
		for _, v in departed do
			v.transition(nil)
		end
		for _, item in list do
			local key = item.key
			local result = slotBinder.get(key)
			local view = result.view
			local value = valuesByKey[key]
			if
				value == nil
				or value.view ~= view
				or value.assignment ~= result.assignment
				or value.destination ~= item.destination
			then
				value = {
					view = view,
					assignment = result.assignment,
					destination = item.destination,
				}
				valuesByKey[key] = value
				view.transition(table.freeze({
					assignment = result.assignment,
					index = nil,
					destination = item.destination,
				}))
			end
			local geometry = item.geometry
			local guiObject = view.portalFrame(false)
			if geometry ~= nil and guiObject ~= nil then
				assert(
					item.destination.kind == Destination.Kind.Rect,
					"Placement: geometry requires a Rect Destination"
				)

				local position = geometry.position
				local size = geometry.size
				if value.position ~= position then
					value.position = position
					guiObject.Position = UDim2.fromOffset(position.X, position.Y)
				end
				if value.size ~= size then
					value.size = size
					guiObject.Size = UDim2.fromOffset(size.X, size.Y)
				end
				if value.zIndex ~= geometry.zIndex then
					value.zIndex = geometry.zIndex
					guiObject.ZIndex = geometry.zIndex
				end
			end
		end
	end

	local function apply(items, list)
		local list2 = table.create(#list)
		for k, item in list do
			local key = item.key
			local assignmentKey = item.assignmentKey
			local changed = item.changed == true
			if assignmentKey ~= nil then
				local value = valuesByKey[key]
				changed = changed or value ~= nil and value.assignment.key ~= assignmentKey
			end
			list2[k] = {
				key = key,
				value = item.value,
				viewType = item.viewType,
				changed = changed,
				assignmentKey = assignmentKey,
			}
		end
		local result

		if items == nil then
			result = slotBinder.sync(list2)
			for k in valuesByKey do
				if slotBinder.get(k) == nil then
					valuesByKey[k] = nil
				end
			end
		else
			result = slotBinder.apply(items, list2)
			for _, item in items do
				if slotBinder.get(item) == nil then
					valuesByKey[item] = nil
				end
			end
		end
		flag2 = true

		if #result.departed + #list > 1 or list[1] ~= nil and list[1].geometry ~= nil then
			SignalsExperimental.batch(function()
				publish(result.departed, list)
			end)
		else
			publish(result.departed, list)
		end
		flag2 = false
	end

	local function exchange(a, b)
		if flag3 then
			error(`{name}: cannot place views after destruction`)
		elseif flag then
			error(`{name}: cannot place views reentrantly`)
		elseif flag2 then
			error(`{name}: cannot place views after a publication failure`)
		end
		flag = true
		local success, result = pcall(apply, a, b)
		flag = false
		if not success then
			error(result, 0)
		end
	end

	local function releaseAll()
		assert(not flag, `{name}: cannot release views during placement`)
		table.clear(valuesByKey)
		local result = slotBinder.releaseAll()
		SignalsExperimental.batch(function()
			for _, v in result do
				v.transition(nil)
			end
		end)
	end

	return {
		exchange = exchange,
		sync = function(p)
			exchange(nil, p)
		end,
		releaseAll = function()
			if not flag3 then
				releaseAll()
			end
		end,
		hasDestroyedView = function(): boolean
			for _, value in valuesByKey do
				if value.view.isHostDestroyed() then
					return true
				end
			end
			return false
		end,
		destroy = function()
			if flag3 then
				return
			end
			releaseAll()
			slotBinder.destroy()
			flag3 = true
		end,
	}
end

return Placement