local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerRoblox").Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact08 = require(script:FindFirstAncestor("ViewRecyclerRoblox").Flags).FFlagViewRecyclerReact08
local ViewRecyclerRoblox = script:FindFirstAncestor("ViewRecyclerRoblox")
local ViewRecycler = require(ViewRecyclerRoblox.Parent.ViewRecycler)

local VacantHosts = require(ViewRecyclerRoblox.RobloxAdapter.VacantHosts)

local function createRecyclingScope(data)
	if FFlagViewRecyclerReact084 then
		assert(
			typeof(data.vacantHostParent) == "Instance",
			"createRecyclingScope: vacantHostParent must be an Instance"
		)
	end

	local itemViewAdapter = data.itemViewAdapter
	local maxPoolSize = data.maxPoolSize

	local function getInstance(value) -- 4 equivalent calls inferred from this helper
		local guiObject = if data.getInstance ~= nil then data.getInstance(value) else value
		assert(
			typeof(guiObject) == "Instance" and guiObject:IsA("GuiObject"),
			"createRecyclingScope: ItemView host must be a GuiObject"
		)

		return guiObject
	end

	local batch = itemViewAdapter.batch or function(callback)
		callback()
	end

	local connections

	if FFlagViewRecyclerReact084 then
		connections = {}
	else
		connections = nil
		if FFlagViewRecyclerReact08 then
			connections = {}
		end
	end
	local recyclingScope = ViewRecycler.Adapter.createRecyclingScope({
		onPoolChanged = if data.diagnostics ~= nil
			then function(data2)
				data.diagnostics({
					kind = ViewRecycler.Diagnostics.EventKind.PoolChanged,
					action = data2.action,
					itemViewType = data2.viewType,
					occupiedDelta = data2.occupiedDelta,
					vacantDelta = data2.vacantDelta,
					totalDelta = data2.totalDelta,
				})
			end
			else nil,
		adapter = {
			create = function(p)
				local result = itemViewAdapter.create(p)

				if FFlagViewRecyclerReact084 then
					connections[result] = getInstance(result).Destroying:Connect(function() end) -- inferred equivalent call
				elseif FFlagViewRecyclerReact08 then
					connections[result] = getInstance(result).Destroying:Connect(function() end) -- inferred equivalent call
				else
					getInstance(result) -- inferred equivalent call
				end

				return result
			end,
			destroy = function(key)
				local connection = if FFlagViewRecyclerReact084 then connections[key] else nil

				if if FFlagViewRecyclerReact084 then connection ~= nil else FFlagViewRecyclerReact08 then
					if FFlagViewRecyclerReact084 then
						connection:Disconnect()
						connections[key] = nil
					else
						local connection2 = connections[key]
						if connection2 ~= nil then
							connection2:Disconnect()
							connections[key] = nil
						end
					end
				end
				if data.destroyItemView ~= nil then
					data.destroyItemView(key)
				else
					getInstance(key):Destroy() -- inferred equivalent call
				end
			end,
			onCreated = itemViewAdapter.onCreated,
			onEvicted = itemViewAdapter.onEvicted,
			batch = batch,
			isDestroyed = if FFlagViewRecyclerReact084 then function(key): boolean
					local connection = connections[key]
					return connection ~= nil and not connection.Connected
				end
				elseif FFlagViewRecyclerReact08 then function(key): boolean
					local connection = connections[key]
					return connection ~= nil and not connection.Connected
				end
				else nil,
		},
	})

	local functions
	if FFlagViewRecyclerReact084 then
		local vacantHosts = VacantHosts.new()
		vacantHosts.setParent(data.vacantHostParent)

		functions = {
			bind = function(p)
				local clone = table.clone(p)
				if clone.capacity == nil then
					clone.capacity = maxPoolSize
				end
				return recyclingScope.bind(clone)
			end,
			dispose = function()
				recyclingScope.dispose()
				vacantHosts.destroy()
			end,
		}
		VacantHosts.register(functions, vacantHosts)
	end

	if FFlagViewRecyclerReact084 then
		return functions
	end
	return {
		bind = function(p)
			local clone = table.clone(p)
			if clone.capacity == nil then
				clone.capacity = maxPoolSize
			end
			return recyclingScope.bind(clone)
		end,
		dispose = recyclingScope.dispose,
	}
end

return { create = createRecyclingScope }