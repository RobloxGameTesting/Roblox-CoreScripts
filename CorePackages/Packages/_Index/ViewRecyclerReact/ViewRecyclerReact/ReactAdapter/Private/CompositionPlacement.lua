local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact08 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact08
local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")
local ViewRecycler = require(ViewRecyclerReact.Parent.ViewRecycler)
local Destination = require(script.Parent.Destination)
local Placement = require(script.Parent.Placement)

local PlacementKind = require(script.Parent.PlacementKind)
local React = require(ViewRecyclerReact.Parent.React)
local RecyclableView = require(script.Parent.RecyclableView)
local RecyclableViewRegistry = require(script.Parent.RecyclableViewRegistry)
local Signals = require(ViewRecyclerReact.Parent.Signals)

local vacantHosts
if FFlagViewRecyclerReact084 then
	vacantHosts = require(ViewRecyclerReact.Parent.ViewRecyclerRoblox).Internal.VacantHosts
end

local CompositionPlacement = {}

local function compositeKey(key: string, p: number): string -- 3 equivalent calls inferred from this helper
	return `{#key}:{key}:{p}`
end

function CompositionPlacement.new(recyclingScope)
	local placement
	local vacantHosts2, slotBinder
	if FFlagViewRecyclerReact084 then
		placement = Placement.new(recyclingScope, {
			name = "CompositionPlacement",
			namespace = "composition",
		})
		vacantHosts2 = vacantHosts.forScope(recyclingScope)
	else
		placement = nil
		slotBinder = nil
		if FFlagViewRecyclerReact08 then
			placement = Placement.new(recyclingScope, {
				name = "CompositionPlacement",
				namespace = "composition",
			})
		else
			slotBinder = ViewRecycler.Adapter.createSlotBinder({
				recyclingScope = recyclingScope,
				prepareDesiredAssignment = function(p)
					local value = p.value
					return {
						key = compositeKey(value.parentAssignment.key, tonumber(p.key)), -- inferred equivalent call
						value = value.itemSignal,
					}
				end,
			})
		end
	end
	local states = {}
	local destinationsByPlacementId, byPlacementId
	local valuesByKey
	if FFlagViewRecyclerReact084 then
		destinationsByPlacementId = {}

		byPlacementId = {}
	else
		destinationsByPlacementId = nil
		byPlacementId = nil
		valuesByKey = nil
		if FFlagViewRecyclerReact08 then
			destinationsByPlacementId = {}

			byPlacementId = {}
		else
			valuesByKey = {}
		end
	end
	local object = setmetatable({}, { __mode = "k" })
	local count = 1
	local set = {}
	local debounce = false
	local count2 = 0

	local flag
	if not FFlagViewRecyclerReact084 then
		flag = nil
		if not FFlagViewRecyclerReact08 then
			flag = false
		end
	end
	local flag2 = false

	local compositionPlacement
	local slotFor
	local desiredFor, makeState
	if FFlagViewRecyclerReact084 then
		function slotFor(placementId: number)
			local state = states[placementId]
			if state == nil then
				return nil
			end
			local parentSignal = state.parentSignal(false)
			local viewType = state.viewType(false)
			local placeholder = state.placeholder
			if viewType == nil or parentSignal == nil or placeholder == nil then
				return nil
			end
			local destination = destinationsByPlacementId[placementId]
			if destination == nil or destination.placeholder ~= placeholder then
				destination = table.freeze({
					kind = Destination.Kind.Composition,
					placementId = placementId,
					placeholder = placeholder,
					automaticSize = Enum.AutomaticSize.XY,
					vacantHosts = vacantHosts2,
				})
				destinationsByPlacementId[placementId] = destination
			end
			local entry = byPlacementId[placementId]
			return {
				key = tostring(placementId),
				viewType = viewType,
				value = state.itemSignal,
				assignmentKey = compositeKey(parentSignal.key, placementId), -- inferred equivalent call
				changed = entry ~= nil and entry ~= parentSignal,
				destination = destination,
			}, parentSignal
		end
	else
		slotFor = nil
		desiredFor = nil
		makeState = nil
		if FFlagViewRecyclerReact08 then
			function slotFor(placementId: number)
				local state = states[placementId]
				if state == nil then
					return nil
				end
				local parentSignal = state.parentSignal(false)
				local viewType = state.viewType(false)
				local placeholder = state.placeholder
				if viewType == nil or parentSignal == nil or placeholder == nil then
					return nil
				end
				local destination = destinationsByPlacementId[placementId]
				if destination == nil or destination.placeholder ~= placeholder then
					destination = table.freeze({
						kind = Destination.Kind.Composition,
						placementId = placementId,
						placeholder = placeholder,
						automaticSize = Enum.AutomaticSize.XY,
					})
					destinationsByPlacementId[placementId] = destination
				end
				local entry = byPlacementId[placementId]
				return {
					key = tostring(placementId),
					viewType = viewType,
					value = state.itemSignal,
					assignmentKey = compositeKey(parentSignal.key, placementId), -- inferred equivalent call
					changed = entry ~= nil and entry ~= parentSignal,
					destination = destination,
				}, parentSignal
			end
		else
			function desiredFor(placementId: number)
				local placement = states[placementId]
				if placement == nil then
					return nil
				end
				local parentAssignment = placement.parentSignal(false)
				local active = placement.active
				local v = active == nil or (if type(active) == "function" then active(false) else active)
				if not v or parentAssignment == nil or placement.placeholder == nil then
					return nil
				end
				return {
					placementId = placementId,
					placement = placement,
					parentAssignment = parentAssignment,
					placeholder = placement.placeholder,
				}
			end

			function makeState(p, assignment)
				local destination = table.freeze({
					kind = PlacementKind.Composition,
					placementId = p.placementId,
					placeholder = p.placeholder,
					automaticSize = Enum.AutomaticSize.XY,
					compositionPlacement = compositionPlacement,
				})
				return table.freeze({
					assignment = assignment,
					index = nil,
					destination = destination,
				})
			end
		end
	end

	local function reconcileDirty()
		local placementIds = {}
		for placementId in set do
			table.insert(placementIds, placementId)
		end
		table.sort(placementIds)

		local byPlacementId2
		if not FFlagViewRecyclerReact084 then
			byPlacementId2 = nil
			if not FFlagViewRecyclerReact08 then
				byPlacementId2 = {}
			end
		end

		local texts = {}
		local list = {}

		local byPlacementId3

		if FFlagViewRecyclerReact084 then
			byPlacementId3 = {}
		else
			byPlacementId3 = nil
			if FFlagViewRecyclerReact08 then
				byPlacementId3 = {}
			end
		end

		for _, placementId in placementIds do
			local v, v2

			if FFlagViewRecyclerReact084 then
				v, v2 = slotFor(placementId)
			else
				v = nil
				v2 = nil
			end
			if if FFlagViewRecyclerReact084 then v ~= nil else FFlagViewRecyclerReact08 then
				if FFlagViewRecyclerReact084 then
					table.insert(list, v)
					byPlacementId3[placementId] = v2
				else
					local v3, v4 = slotFor(placementId)
					if v3 ~= nil then
						table.insert(list, v3)
						byPlacementId3[placementId] = v4
					else
						destinationsByPlacementId[placementId] = nil
						table.insert(texts, tostring(placementId))
					end
				end
			elseif FFlagViewRecyclerReact084 then
				destinationsByPlacementId[placementId] = nil
				table.insert(texts, tostring(placementId))
			else
				local desired = desiredFor(placementId)
				local value = valuesByKey[placementId]
				if desired ~= nil then
					byPlacementId2[placementId] = desired
					local value2
					if
						value ~= nil
						and value.source.parentAssignment == desired.parentAssignment
						and value.source.itemSignal == desired.placement.itemSignal
					then
						value2 = value.source
					else
						value2 = table.freeze({
							parentAssignment = desired.parentAssignment,
							itemSignal = desired.placement.itemSignal,
						})
					end
					table.insert(list, {
						key = tostring(placementId),
						value = value2,
						viewType = desired.placement.viewType,
						placementId = placementId,
					})
				elseif value ~= nil then
					table.insert(texts, tostring(placementId))
				end
			end
		end

		table.clear(set)
		local success, result
		local success2, result2
		if FFlagViewRecyclerReact084 then
			success, result = pcall(placement.exchange, texts, list)
		else
			success = nil
			result = nil
			success2 = nil
			result2 = nil
			if FFlagViewRecyclerReact08 then
				success, result = pcall(placement.exchange, texts, list)
			else
				success2, result2 = pcall(slotBinder.apply, texts, list)
			end
		end
		if not (if FFlagViewRecyclerReact084 then success elseif FFlagViewRecyclerReact08 then success else success2) then
			for _, placementId in placementIds do
				set[placementId] = true
			end
			error(
				if FFlagViewRecyclerReact084 then result elseif FFlagViewRecyclerReact08 then result else result2,
				0
			)
		end
		for _, placementId in placementIds do
			if FFlagViewRecyclerReact084 or FFlagViewRecyclerReact08 then
				byPlacementId[placementId] = byPlacementId3[placementId]
			elseif byPlacementId2[placementId] == nil then
				valuesByKey[placementId] = nil
			end
		end

		if not FFlagViewRecyclerReact084 and not FFlagViewRecyclerReact08 then
			local viewSet = {}
			for _, v in result2.entered do
				valuesByKey[v.placementId] = {
					view = v.view,
					source = v.value,
					state = nil,
				}
				viewSet[v.view] = true
			end
			for _, v in result2.updated do
				valuesByKey[v.placementId].source = v.value
			end

			flag = true
			for _, v in result2.departed do
				v.transition(nil)
			end
			for _, placementId in placementIds do
				local entry = byPlacementId2[placementId]
				local value = valuesByKey[placementId]
				if entry ~= nil and value ~= nil then
					local result3 = slotBinder.get(tostring(placementId))
					local assignment = result3.assignment
					local state = value.state

					if
						viewSet[value.view]
						or state == nil
						or state.assignment ~= assignment
						or state.destination.placeholder ~= entry.placeholder
					then
						local state2 = makeState(entry, assignment)
						value.state = state2
						value.view.transition(state2)
					end
				end
			end
			flag = false
		end
	end

	local function fn()
		if flag2 or debounce then
			return
		end

		if not FFlagViewRecyclerReact084 and not FFlagViewRecyclerReact08 then
			assert(not flag, "CompositionPlacement: cannot flush after a publication failure")
		end

		debounce = true
		local success, result = pcall(function()
			while next(set) ~= nil do
				reconcileDirty()
			end
		end)
		debounce = false
		if not success then
			error(result, 0)
		end
	end

	local function fn2()
		if not flag2 and next(set) ~= nil and count2 == 0 and not debounce then
			fn()
		end
	end

	local function markDirty(key: number) -- 17 equivalent calls inferred from this helper
		if not flag2 then
			set[key] = true
			fn2()
		end
	end

	local markDirtyOnChange

	if FFlagViewRecyclerReact084 then
		function markDirtyOnChange(p: number, callback)
			local lastValue
			local flag = false
			return Signals.createEffect(function(p2)
				local result = callback(p2)
				if not flag or lastValue ~= result then
					flag = true
					lastValue = result
					markDirty(p) -- inferred equivalent call
				end
			end)
		end
	else
		markDirtyOnChange = nil
		if FFlagViewRecyclerReact08 then
			function markDirtyOnChange(p: number, callback)
				local lastValue
				local flag = false
				return Signals.createEffect(function(p2)
					local result = callback(p2)
					if not flag or lastValue ~= result then
						flag = true
						lastValue = result
						markDirty(p) -- inferred equivalent call
					end
				end)
			end
		end
	end

	local function fn3(callback)
		count2 += 1
		local list = table.pack(pcall(callback))
		count2 -= 1
		if not list[1] then
			error(list[2], 0)
		end
		fn2()
		return table.unpack(list, 2, list.n)
	end

	compositionPlacement = {
		register = if FFlagViewRecyclerReact084 then function(viewType, key, parentSignal, itemSignal, placeholder)
				return fn3(function()
					assert(not flag2, "CompositionPlacement: cannot register after destroy")
					local v = object[key]
					if v == nil then
						v = count
						count += 1
						object[key] = v
					end
					assert(states[v] == nil, "CompositionPlacement: placement is already registered")
					local state = {
						viewType = viewType,
						parentSignal = parentSignal,
						itemSignal = itemSignal,
						placeholder = placeholder,
						disposeViewTypeEffect = nil,
						disposeParentAssignmentEffect = nil,
					}
					states[v] = state
					state.disposeViewTypeEffect = markDirtyOnChange(v, viewType)
					state.disposeParentAssignmentEffect = markDirtyOnChange(v, parentSignal)
					markDirty(v) -- inferred equivalent call

					local flag = true
					return {
						setViewType = function(viewType)
							fn3(function()
								if not flag or flag2 or state.viewType == viewType then
									return
								end
								if state.disposeViewTypeEffect ~= nil then
									state.disposeViewTypeEffect()
								end
								state.viewType = viewType
								state.disposeViewTypeEffect = markDirtyOnChange(v, viewType)
							end)
						end,
						setPlaceholder = function(placeholder)
							fn3(function()
								if flag and not flag2 and state.placeholder ~= placeholder then
									state.placeholder = placeholder
									markDirty(v) -- inferred equivalent call
								end
							end)
						end,
						setItemSignal = function(itemSignal)
							fn3(function()
								if flag and not flag2 and state.itemSignal ~= itemSignal then
									state.itemSignal = itemSignal
									markDirty(v) -- inferred equivalent call
								end
							end)
						end,
						unregister = function()
							fn3(function()
								if not flag then
									return
								end
								flag = false
								if flag2 then
									return
								end
								if state.disposeViewTypeEffect ~= nil then
									state.disposeViewTypeEffect()
								end
								if state.disposeParentAssignmentEffect ~= nil then
									state.disposeParentAssignmentEffect()
								end
								states[v] = nil
								markDirty(v) -- inferred equivalent call
							end)
						end,
					}
				end)
			end
			elseif FFlagViewRecyclerReact08 then function(viewType, key, parentSignal, itemSignal, placeholder)
				return fn3(function()
					assert(not flag2, "CompositionPlacement: cannot register after destroy")
					local v = object[key]
					if v == nil then
						v = count
						count += 1
						object[key] = v
					end
					assert(states[v] == nil, "CompositionPlacement: placement is already registered")

					local state = {
						viewType = viewType,
						parentSignal = parentSignal,
						itemSignal = itemSignal,
						placeholder = placeholder,
						disposeViewTypeEffect = nil,
						disposeParentAssignmentEffect = nil,
					}
					states[v] = state
					state.disposeViewTypeEffect = markDirtyOnChange(v, viewType)
					state.disposeParentAssignmentEffect = markDirtyOnChange(v, parentSignal)
					markDirty(v) -- inferred equivalent call

					local flag = true
					return {
						setViewType = function(viewType)
							fn3(function()
								if not flag or flag2 or state.viewType == viewType then
									return
								end
								if state.disposeViewTypeEffect ~= nil then
									state.disposeViewTypeEffect()
								end
								state.viewType = viewType
								state.disposeViewTypeEffect = markDirtyOnChange(v, viewType)
							end)
						end,
						setPlaceholder = function(placeholder)
							fn3(function()
								if flag and not flag2 and state.placeholder ~= placeholder then
									state.placeholder = placeholder
									markDirty(v) -- inferred equivalent call
								end
							end)
						end,
						setItemSignal = function(itemSignal)
							fn3(function()
								if flag and not flag2 and state.itemSignal ~= itemSignal then
									state.itemSignal = itemSignal
									markDirty(v) -- inferred equivalent call
								end
							end)
						end,
						unregister = function()
							fn3(function()
								if not flag then
									return
								end
								flag = false
								if flag2 then
									return
								end
								if state.disposeViewTypeEffect ~= nil then
									state.disposeViewTypeEffect()
								end
								if state.disposeParentAssignmentEffect ~= nil then
									state.disposeParentAssignmentEffect()
								end
								states[v] = nil
								markDirty(v) -- inferred equivalent call
							end)
						end,
					}
				end)
			end
			else function(viewType, key, parentSignal, itemSignal, placeholder, active)
				return fn3(function()
					assert(not flag2, "CompositionPlacement: cannot register after destroy")
					local v = object[key]
					if v == nil then
						v = count
						count += 1
						object[key] = v
					end
					assert(states[v] == nil, "CompositionPlacement: placement is already registered")

					local state = {
						viewType = viewType,
						parentSignal = parentSignal,
						itemSignal = itemSignal,
						placeholder = placeholder,
						active = active,
						disposeActiveEffect = nil,
						disposeParentAssignmentEffect = nil,
					}
					states[v] = state
					local function subscribeActive() -- 2 equivalent calls inferred from this helper
						if type(state.active) == "function" then
							state.disposeActiveEffect = Signals.createEffect(function(p)
								state.active(p)
								markDirty(v) -- inferred equivalent call
							end)
						end
					end

					subscribeActive() -- inferred equivalent call

					local lastValue
					local flag = false
					state.disposeParentAssignmentEffect = Signals.createEffect(function(p)
						local result = parentSignal(p)
						if not flag or lastValue ~= result then
							flag = true
							lastValue = result
							markDirty(v) -- inferred equivalent call
						end
					end)
					markDirty(v) -- inferred equivalent call

					local flag3 = true
					return {
						setActive = function(active)
							fn3(function()
								if not flag3 or flag2 or state.active == active then
									return
								end
								if state.disposeActiveEffect ~= nil then
									state.disposeActiveEffect()
									state.disposeActiveEffect = nil
								end
								state.active = active
								subscribeActive() -- inferred equivalent call
								markDirty(v) -- inferred equivalent call
							end)
						end,
						setPlaceholder = function(placeholder)
							fn3(function()
								if flag3 and not flag2 and state.placeholder ~= placeholder then
									state.placeholder = placeholder
									markDirty(v) -- inferred equivalent call
								end
							end)
						end,
						setItemSignal = function(itemSignal)
							fn3(function()
								if flag3 and not flag2 and state.itemSignal ~= itemSignal then
									state.itemSignal = itemSignal
									markDirty(v) -- inferred equivalent call
								end
							end)
						end,
						unregister = function()
							fn3(function()
								if not flag3 then
									return
								end
								flag3 = false
								if flag2 then
									return
								end
								if state.disposeActiveEffect ~= nil then
									state.disposeActiveEffect()
								end
								if state.disposeParentAssignmentEffect ~= nil then
									state.disposeParentAssignmentEffect()
								end
								states[v] = nil
								markDirty(v) -- inferred equivalent call
							end)
						end,
					}
				end)
			end,

		destroy = function()
			if flag2 then
				return
			end
			flag2 = true
			table.clear(set)

			if FFlagViewRecyclerReact084 then
				for _, state in states do
					if state.disposeViewTypeEffect ~= nil then
						state.disposeViewTypeEffect()
					end
					if state.disposeParentAssignmentEffect ~= nil then
						state.disposeParentAssignmentEffect()
					end
				end
				placement.destroy()
			elseif FFlagViewRecyclerReact08 then
				for _, state in states do
					if state.disposeViewTypeEffect ~= nil then
						state.disposeViewTypeEffect()
					end
					if state.disposeParentAssignmentEffect ~= nil then
						state.disposeParentAssignmentEffect()
					end
				end
				placement.destroy()
			else
				for _, state in states do
					if state.disposeActiveEffect ~= nil then
						state.disposeActiveEffect()
					end
					if state.disposeParentAssignmentEffect ~= nil then
						state.disposeParentAssignmentEffect()
					end
				end
				for _, value in valuesByKey do
					value.view.transition(nil)
				end
				slotBinder.destroy()
			end

			table.clear(states)
			table.clear(
				if FFlagViewRecyclerReact084 then destinationsByPlacementId elseif FFlagViewRecyclerReact08 then destinationsByPlacementId else valuesByKey
			)

			if FFlagViewRecyclerReact084 or FFlagViewRecyclerReact08 then
				table.clear(byPlacementId)
			end
		end,

		flush = if FFlagViewRecyclerReact084 then nil elseif FFlagViewRecyclerReact08 then nil else fn,
	}
	return compositionPlacement
end

return CompositionPlacement