local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact08 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact08
local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")
local ViewRecycler = require(ViewRecyclerReact.Parent.ViewRecycler)

local CompositionPlacement = require(script.Parent.CompositionPlacement)
local React = require(ViewRecyclerReact.Parent.React)
local RecyclableView = require(script.Parent.RecyclableView)
local RecyclableViewHost = require(ViewRecyclerReact.ReactAdapter.RecyclableViewHost)
local RecyclableViewRegistry = require(script.Parent.RecyclableViewRegistry)
local SignalsExperimental = require(ViewRecyclerReact.Parent.SignalsExperimental)

local vacantHosts
if FFlagViewRecyclerReact084 then
	vacantHosts = require(ViewRecyclerReact.Parent.ViewRecyclerRoblox).Internal.VacantHosts
end

local createElement = React.createElement

local RecyclingRoot = {}

if FFlagViewRecyclerReact084 then
	function RecyclingRoot.new(callback, p: number?)
		local valuesByKey = {}
		local count = 1
		local flag = false
		local scope
		local capacity = p
		local keys = {}
		local dict = {}

		local function onPoolChanged(data)
			if #keys == 0 then
				return
			end
			local v = {
				kind = ViewRecycler.Diagnostics.EventKind.PoolChanged,
				action = data.action,
				itemViewType = data.viewType,
				occupiedDelta = data.occupiedDelta,
				vacantDelta = data.vacantDelta,
				totalDelta = data.totalDelta,
			}
			for _, fn in table.clone(keys) do
				fn(v)
			end
		end
		local v = { onPoolChanged = onPoolChanged }

		local compositionPlacement
		local object = vacantHosts.new()

		local function notifyChanged() -- 2 equivalent calls inferred from this helper
			if not flag then
				callback()
			end
		end

		local functions = {
			allocateId = function()
				assert(not flag, "RecyclingRoot: cannot allocate after destroy")
				local id = count
				count += 1
				return id
			end,
			addHosts = function(items, callback, callback2)
				assert(not flag, "RecyclingRoot: cannot add hosts after destroy")
				local flag2 = false
				for _, item in items do
					assert(valuesByKey[item] == nil, "RecyclingRoot: resource host is already registered")
					valuesByKey[item] = {
						key = callback(item),
						render = callback2(item),
					}
					flag2 = true
				end
				if flag2 then
					notifyChanged() -- inferred equivalent call
				end
			end,
			removeHosts = function(items)
				local flag = false
				for _, item in items do
					if valuesByKey[item] ~= nil then
						valuesByKey[item] = nil
						flag = true
					end
				end
				if flag then
					notifyChanged() -- inferred equivalent call
				end
			end,
		}

		local function getScope()
			assert(not flag, "RecyclingRoot: cannot get a Recycling scope after destroy")
			if scope ~= nil then
				return scope
			end

			v.adapter = {
				create = function(p)
					assert(
						RecyclableViewRegistry.isRegistered(p),
						"RecyclingScope: cannot create an unregistered Recyclable view type"
					)

					return RecyclableView(functions.allocateId(), p, nil, compositionPlacement)
				end,
				destroy = function(p)
					p.destroy()
				end,
				onCreated = function(items)
					functions.addHosts(items, function(p)
						return `RecyclableView{p.id}`
					end, function(itemView)
						return function(createPortal)
							return createElement(RecyclableViewHost, {
								itemView = itemView,
								createPortal = createPortal,
							})
						end
					end)
				end,
				onEvicted = function(items)
					functions.removeHosts(items)
				end,
				batch = SignalsExperimental.batch,
				isDestroyed = function(p)
					return p.isHostDestroyed()
				end,
			}
			local recyclingScope = ViewRecycler.Adapter.createRecyclingScope(v)
			local v2 = {
				bind = function(p)
					local clone = table.clone(p)
					clone.capacity = capacity
					return recyclingScope.bind(clone)
				end,
				dispose = recyclingScope.dispose,
			}

			scope = v2
			vacantHosts.register(v2, object)
			compositionPlacement = CompositionPlacement.new(v2)
			return scope
		end

		return {
			getScope = getScope,
			setMaxPoolSize = function(maxPoolSize)
				if maxPoolSize == capacity then
					return
				end
				capacity = maxPoolSize
				if scope ~= nil then
					scope.bind({
						releases = {},
						requests = {},
					})
				end
			end,
			observePool = function(key)
				local entry = dict[key]
				if entry == nil then
					table.insert(keys, key)
				end
				dict[key] = (entry or 0) + 1
				local flag = true
				return function()
					if not flag then
						return
					end
					flag = false
					local v = dict[key] - 1
					if v > 0 then
						dict[key] = v
						return
					end
					dict[key] = nil
					table.remove(keys, table.find(keys, key))
				end
			end,
			getPortalChildren = function(p)
				local portalChildren = {}
				for _, value in valuesByKey do
					portalChildren[value.key] = value.render(p)
				end
				return portalChildren
			end,
			setVacantHostParent = function(parent)
				if not flag then
					object.setParent(parent)
				end
			end,
			destroy = function()
				if flag then
					return
				end
				flag = true
				if compositionPlacement ~= nil then
					compositionPlacement.destroy()
				end
				compositionPlacement = nil
				if scope ~= nil then
					scope.dispose()
				end
				scope = nil
				object.destroy()
				table.clear(valuesByKey)
			end,
		}
	end
elseif FFlagViewRecyclerReact08 then
	function RecyclingRoot.new(callback, p: number?)
		local valuesByKey = {}
		local count = 1
		local flag = false
		local scope
		local capacity = p
		local keys = {}
		local dict = {}

		local function onPoolChanged(data)
			if #keys == 0 then
				return
			end
			local v = {
				kind = ViewRecycler.Diagnostics.EventKind.PoolChanged,
				action = data.action,
				itemViewType = data.viewType,
				occupiedDelta = data.occupiedDelta,
				vacantDelta = data.vacantDelta,
				totalDelta = data.totalDelta,
			}
			for _, fn in table.clone(keys) do
				fn(v)
			end
		end
		local v = { onPoolChanged = onPoolChanged }

		local compositionPlacement

		local function notifyChanged() -- 2 equivalent calls inferred from this helper
			if not flag then
				callback()
			end
		end

		local functions = {
			allocateId = function()
				assert(not flag, "RecyclingRoot: cannot allocate after destroy")
				local id = count
				count += 1
				return id
			end,
			addHosts = function(items, callback, callback2)
				assert(not flag, "RecyclingRoot: cannot add hosts after destroy")
				local flag2 = false
				for _, item in items do
					assert(valuesByKey[item] == nil, "RecyclingRoot: resource host is already registered")
					valuesByKey[item] = {
						key = callback(item),
						render = callback2(item),
					}
					flag2 = true
				end
				if flag2 then
					notifyChanged() -- inferred equivalent call
				end
			end,
			removeHosts = function(items)
				local flag = false
				for _, item in items do
					if valuesByKey[item] ~= nil then
						valuesByKey[item] = nil
						flag = true
					end
				end
				if flag then
					notifyChanged() -- inferred equivalent call
				end
			end,
		}

		local function getScope()
			assert(not flag, "RecyclingRoot: cannot get a Recycling scope after destroy")
			if scope ~= nil then
				return scope
			end

			v.adapter = {
				create = function(p)
					assert(
						RecyclableViewRegistry.isRegistered(p),
						"RecyclingScope: cannot create an unregistered Recyclable view type"
					)

					return RecyclableView(functions.allocateId(), p, nil, compositionPlacement)
				end,
				destroy = function(p)
					p.destroy()
				end,
				onCreated = function(items)
					functions.addHosts(items, function(p)
						return `RecyclableView{p.id}`
					end, function(itemView)
						return function(createPortal)
							return createElement(RecyclableViewHost, {
								itemView = itemView,
								createPortal = createPortal,
							})
						end
					end)
				end,
				onEvicted = function(items)
					functions.removeHosts(items)
				end,
				batch = SignalsExperimental.batch,
				isDestroyed = function(p)
					return p.isHostDestroyed()
				end,
			}
			local recyclingScope = ViewRecycler.Adapter.createRecyclingScope(v)
			local v2 = {
				bind = function(p)
					local clone = table.clone(p)
					clone.capacity = capacity
					return recyclingScope.bind(clone)
				end,
				dispose = recyclingScope.dispose,
			}

			scope = v2
			compositionPlacement = CompositionPlacement.new(v2)
			return scope
		end

		return {
			getScope = getScope,
			setMaxPoolSize = function(maxPoolSize)
				if maxPoolSize == capacity then
					return
				end
				capacity = maxPoolSize
				if scope ~= nil then
					scope.bind({
						releases = {},
						requests = {},
					})
				end
			end,
			observePool = function(key)
				local entry = dict[key]
				if entry == nil then
					table.insert(keys, key)
				end
				dict[key] = (entry or 0) + 1
				local flag = true
				return function()
					if not flag then
						return
					end
					flag = false
					local v = dict[key] - 1
					if v > 0 then
						dict[key] = v
						return
					end
					dict[key] = nil
					table.remove(keys, table.find(keys, key))
				end
			end,
			getPortalChildren = function(p)
				local portalChildren = {}
				for _, value in valuesByKey do
					portalChildren[value.key] = value.render(p)
				end
				return portalChildren
			end,
			destroy = function()
				if flag then
					return
				end
				flag = true
				if compositionPlacement ~= nil then
					compositionPlacement.destroy()
				end
				compositionPlacement = nil
				if scope ~= nil then
					scope.dispose()
				end
				scope = nil
				table.clear(valuesByKey)
			end,
		}
	end
else
	function RecyclingRoot.new(callback, _: number?)
		local valuesByKey = {}
		local count = 1
		local flag = false
		local scope

		local function notifyChanged() -- 2 equivalent calls inferred from this helper
			if not flag then
				callback()
			end
		end

		local functions = {
			allocateId = function()
				assert(not flag, "RecyclingRoot: cannot allocate after destroy")
				local id = count
				count += 1
				return id
			end,
			addHosts = function(items, callback, callback2)
				assert(not flag, "RecyclingRoot: cannot add hosts after destroy")
				local flag2 = false
				for _, item in items do
					assert(valuesByKey[item] == nil, "RecyclingRoot: resource host is already registered")
					valuesByKey[item] = {
						key = callback(item),
						render = callback2(item),
					}
					flag2 = true
				end
				if flag2 then
					notifyChanged() -- inferred equivalent call
				end
			end,
			removeHosts = function(items)
				local flag = false
				for _, item in items do
					if valuesByKey[item] ~= nil then
						valuesByKey[item] = nil
						flag = true
					end
				end
				if flag then
					notifyChanged() -- inferred equivalent call
				end
			end,
		}

		local function getScope(p)
			assert(not flag, "RecyclingRoot: cannot get a Recycling scope after destroy")
			if scope ~= nil then
				return scope
			end

			local capacity = p.maxPoolSize
			local recyclingScope = ViewRecycler.Adapter.createRecyclingScope({
				onPoolChanged = if p.diagnostics ~= nil
					then function(data)
						p.diagnostics({
							kind = ViewRecycler.Diagnostics.EventKind.PoolChanged,
							action = data.action,
							itemViewType = data.viewType,
							occupiedDelta = data.occupiedDelta,
							vacantDelta = data.vacantDelta,
							totalDelta = data.totalDelta,
						})
					end
					else nil,
				adapter = {
					create = function(p)
						local metadata = RecyclableViewRegistry.getMetadata(p)
						assert(metadata ~= nil, "RecyclingScope: cannot create an unregistered Recyclable view type")

						return RecyclableView(
							functions.allocateId(),
							p,
							nil,
							metadata.readiness,
							metadata.hideWhilePending
						)
					end,
					destroy = function(p)
						p.destroy()
					end,
					onCreated = function(items)
						functions.addHosts(items, function(p)
							return `RecyclableView{p.id}`
						end, function(itemView)
							return function(createPortal)
								return createElement(RecyclableViewHost, {
									itemView = itemView,
									createPortal = createPortal,
								})
							end
						end)
					end,
					onEvicted = function(items)
						functions.removeHosts(items)
					end,
					batch = SignalsExperimental.batch,
				},
			})
			scope = {
				bind = function(p)
					local clone = table.clone(p)
					if clone.updateCapacity then
						capacity = clone.capacity
						clone.updateCapacity = nil
					elseif clone.capacity == nil then
						clone.capacity = capacity
					else
						capacity = clone.capacity
					end
					return recyclingScope.bind(clone)
				end,
				dispose = recyclingScope.dispose,
			}

			return scope
		end

		return {
			getScope = getScope,
			getPortalChildren = function(p)
				local portalChildren = {}
				for _, value in valuesByKey do
					portalChildren[value.key] = value.render(p)
				end
				return portalChildren
			end,
			destroy = function()
				if flag then
					return
				end
				flag = true
				if scope ~= nil then
					scope.dispose()
				end
				scope = nil
				table.clear(valuesByKey)
			end,
		}
	end
end

return RecyclingRoot