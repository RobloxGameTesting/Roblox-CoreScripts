local SceneUnderstanding = script:FindFirstAncestor("SceneUnderstanding")

local DataModelTraversalOptions = require(SceneUnderstanding.options.DataModelTraversalOptions)

local function createLazyInstanceCollector(instances, callback, p)
	local dataModelTraversalOptions = DataModelTraversalOptions.new(p)

	local debounce = false
	local result = {}
	local sum = 0
	local connections = {}
	local thread
	local list = {}
	local set = {}

	local function getBatchCount(): number -- 2 equivalent calls inferred from this helper
		return math.min(#list, dataModelTraversalOptions.instanceProcessingLimit)
	end

	local function onAncestryChanged(p)
		if p.Parent == nil then
			local index = table.find(result, p)
			if index then
				table.remove(result, index)
			end
		end
	end

	local function processStack(): boolean
		local batchCount = getBatchCount() -- inferred equivalent call
		for _ = 1, batchCount do
			local instance = table.remove(list, #list)

			if instance then
				if not callback or callback(instance) then
					table.insert(result, instance)
					table.insert(connections, instance.AncestryChanged:Connect(onAncestryChanged))
				end

				for _, child in instance:GetChildren() do
					table.insert(list, child)
				end
			end
		end

		sum += batchCount

		for k in set do
			task.spawn(function()
				k(result)
			end)
		end

		if #list == 0 then
			debounce = false

			return false
		end

		if sum >= dataModelTraversalOptions.instanceProcessingLimit then
			sum = 0
			return true
		end
		return false
	end

	local function startProcessingLoop() -- 3 equivalent calls inferred from this helper
		if debounce or getBatchCount() == 0 then -- inferred equivalent call
			return
		end

		debounce = true

		processStack()

		thread = task.spawn(function()
			task.wait()

			while debounce do
				local result = processStack()

				if debounce and result then
					task.wait()
				end
			end
		end)
	end

	local function onDescendantAdded(descendant)
		table.insert(list, descendant)

		if not debounce then
			startProcessingLoop() -- inferred equivalent call
		end
	end

	local function listen()
		for _, instance in instances do
			table.insert(connections, instance.DescendantAdded:Connect(onDescendantAdded))

			for _, child in instance:GetChildren() do
				table.insert(list, child)
			end
		end
		startProcessingLoop() -- inferred equivalent call
	end

	local function onStepped(callback)
		set[callback] = true
		return function()
			set[callback] = nil
		end
	end

	local function destroy()
		debounce = false

		for _, connection in connections do
			connection:Disconnect()
		end

		set = {}

		if thread then
			task.cancel(thread)
		end
	end

	local function setInstancesProcessedPerFrame(instanceProcessingLimit: number)
		dataModelTraversalOptions.instanceProcessingLimit = math.clamp(instanceProcessingLimit, 0, math.huge)
		startProcessingLoop() -- inferred equivalent call
	end

	local function get()
		return result
	end

	return {
		setInstancesProcessedPerFrame = setInstancesProcessedPerFrame,
		listen = listen,
		get = get,
		destroy = destroy,
		onStepped = onStepped,
	}
end

return createLazyInstanceCollector