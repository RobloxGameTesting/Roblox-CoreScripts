local Players = game:GetService("Players")

local InGameAssetReporting = script:FindFirstAncestor("InGameAssetReporting")

local Types = require(InGameAssetReporting.Analysis.Types)
local GetFIntIGARRaycastTargetCount = require(InGameAssetReporting.Flags.GetFIntIGARRaycastTargetCount)
local GetFIntIGARSubtreeDivergenceThresholdPerMille = require(InGameAssetReporting.Flags.GetFIntIGARSubtreeDivergenceThresholdPerMille)
local extractAssetIdsFromInstance = require(InGameAssetReporting.Analysis.extractAssetIdsFromInstance)

local random = Random.new()

function getRandomSampleUniformDisk(vector: Vector2, p: number, viewportSize: Vector2): Vector2
	local count = 0
	local x, y
	repeat
		local angle = random:NextNumber() * 2 * math.pi
		local product = math.sqrt(random:NextNumber()) * p
		local product2 = math.cos(angle) * product
		local product3 = math.sin(angle) * product
		x = vector.X + product2
		y = vector.Y + product3
		count += 1
		if count > 6 then
			return vector
		end
	until x >= 0 and x <= viewportSize.X and y >= 0 and y <= viewportSize.Y

	return Vector2.new(x, y)
end

function interpretAnnotation(vector: Vector2, p: number, callback)
	local flag = false

	local v = {
		hitCountMap = {},
		stats = {
			targetCount = GetFIntIGARRaycastTargetCount(),
			completedCount = 0,
			hitCount = 0,
			resumptionCount = 0,
			wallTime = 0,
			computeTime = 0,
		},
		highlights = {},
		topLevelObjects = {},
		errorReason = nil,
		cancel = function()
			flag = true
		end,
	}

	v.raycastComputation = coroutine.create(function()
		callback(v)
	end)

	local currentCamera = workspace.CurrentCamera
	if currentCamera == nil then
		v.errorReason = "No camera"
		return v
	end

	local viewportSize = currentCamera.ViewportSize

	if vector.X < 0 or vector.X > viewportSize.X or vector.Y < 0 or vector.Y > viewportSize.Y then
		v.errorReason = "Coordinates out of bounds"
		return v
	end

	if p <= 0 or p > math.max(viewportSize.X, viewportSize.Y) then
		v.errorReason = "Invalid radius"
		return v
	end

	local localPlayer = Players.LocalPlayer
	if localPlayer == nil then
		v.errorReason = "No local player"
		return v
	end

	local filterDescendantsInstances = { localPlayer.Character }

	v.raycastComputation = coroutine.create(function()
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = filterDescendantsInstances
		raycastParams.IgnoreWater = true

		local startTime = os.clock()
		local lastTime = os.clock()

		for _ = 1, v.stats.targetCount do
			if flag then
				break
			end
			if lastTime + 1 / 90 < os.clock() then
				v.stats.computeTime += os.clock() - lastTime
				task.wait()
				lastTime = os.clock()
				v.stats.resumptionCount += 1
				if flag then
					break
				end
			end

			local randomSampleUniformDisk = getRandomSampleUniformDisk(vector, p, viewportSize)

			local ray = currentCamera:ViewportPointToRay(randomSampleUniformDisk.X, randomSampleUniformDisk.Y)
			local raycastResult

			for _ = 1, 5 do
				raycastResult = workspace:Raycast(ray.Origin, ray.Direction * 5000, raycastParams)
				if raycastResult == nil then
					break
				end

				local instance = raycastResult.Instance
				local product = (1 - instance.Transparency) * (1 - instance.LocalTransparencyModifier)
				if product > 0.05 then
					break
				end

				table.insert(filterDescendantsInstances, instance)
				raycastParams.FilterDescendantsInstances = filterDescendantsInstances
				raycastResult = nil
			end

			if raycastResult then
				local instance = raycastResult.Instance
				if instance ~= nil then
					v.stats.hitCount += 1
				end

				local key
				while
					instance ~= nil
					and (instance:IsA("PVInstance") or instance:IsA("Accessory"))
					and instance ~= workspace
				do
					if not v.hitCountMap[instance] then
						v.hitCountMap[instance] = {
							raycastHits = 0,
							children = {},
						}
					end
					v.hitCountMap[instance].raycastHits += 1
					if key then
						v.hitCountMap[instance].children[key] = true
					end

					key = instance
					instance = instance.Parent
				end

				if key then
					v.topLevelObjects[key] = (v.topLevelObjects[key] or 0) + 1
				end
			end
			v.stats.completedCount += 1
		end

		v.stats.wallTime = os.clock() - startTime
		v.stats.computeTime += os.clock() - lastTime

		callback(v)
	end)

	return v
end

function createPlayerCharacterReferenceToPlayerMap(players)
	local playersByCharacter = {}
	for _, player in ipairs(players) do
		local character = player.Character
		if character then
			playersByCharacter[character] = player
		end
	end
	return playersByCharacter
end

function descendingOrderBySecondElement(a, b): boolean
	return a[2] > b[2]
end

function createTraversalTaskList(dict, items)
	local result = {}
	local result2 = {}
	local playerCharacterReferenceToPlayerMap = createPlayerCharacterReferenceToPlayerMap(Players:GetPlayers())

	local instances = {}
	for k, item in pairs(items) do
		table.insert(instances, { k, item })
	end
	table.sort(instances, descendingOrderBySecondElement)

	local v = GetFIntIGARSubtreeDivergenceThresholdPerMille() / 1000
	for _, instance in ipairs(instances) do
		local instance2 = instance[1]
		local count = instance[2]

		if playerCharacterReferenceToPlayerMap[instance2] ~= nil then
			table.insert(result2, {
				player = playerCharacterReferenceToPlayerMap[instance2],
				count = count,
			})
		else
			local count2 = 0
			local instance3 = instance2
			while dict[instance3] do
				local entry = dict[instance3]
				local raycastHits = entry.raycastHits
				local children = entry.children
				local count3 = 0
				for k, _ in pairs(children) do
					if dict[k] then
						count3 += 1
					end
				end
				if count3 == 0 then
					break
				end

				local maxRaycastHits = 0
				for k, _ in pairs(children) do
					if dict[k] then
						maxRaycastHits = math.max(maxRaycastHits, dict[k].raycastHits)
					end
				end

				if v > maxRaycastHits / raycastHits then
					break
				end

				local foundKey
				local raycastHits2 = 0
				for k, _ in pairs(children) do
					if dict[k] and raycastHits2 < dict[k].raycastHits then
						foundKey = k
						raycastHits2 = dict[k].raycastHits
					end
				end

				instance3 = foundKey
				count2 += 1
			end

			table.insert(result, {
				instance = instance3,
				count = count,
			})
			if instance3 ~= instance2 then
				table.insert(result, {
					instance = instance2,
					count = count,
				})
			end
		end
	end
	return result, result2
end

function mutateMergeExtractedAssets(dict, extractedAssets, assetIdsFromInstance)
	for _, v in ipairs(assetIdsFromInstance.Image) do
		if dict[v] then
			continue
		end
		dict[v] = true
		table.insert(extractedAssets.Image, v)
	end
	for _, v in ipairs(assetIdsFromInstance.Mesh) do
		if dict[v] then
			continue
		end
		dict[v] = true
		table.insert(extractedAssets.Mesh, v)
	end
	for _, v in ipairs(assetIdsFromInstance.Video) do
		if dict[v] then
			continue
		end
		dict[v] = true
		table.insert(extractedAssets.Video, v)
	end
	for _, v in ipairs(assetIdsFromInstance.Model) do
		if dict[v] then
			continue
		end
		dict[v] = true
		table.insert(extractedAssets.Model, v)
	end
	for _, v in ipairs(assetIdsFromInstance.Package) do
		if dict[v.id] then
			continue
		end
		dict[v.id] = true
		table.insert(extractedAssets.Package, v)
	end

	if game:GetEngineFeature("ExperienceStateCaptureExperienceChatSupport") then
		for _, v in ipairs(assetIdsFromInstance.Text) do
			if dict[v] then
				continue
			end
			dict[v] = true
			table.insert(extractedAssets.Text, v)
		end
	end
end

function interpretInstanceListForGUIObjects(guiObjects)
	local v = {
		hitCountMap = {},
		stats = {
			targetCount = 0,
			completedCount = 0,
			hitCount = 0,
			resumptionCount = 0,
			wallTime = 0,
			computeTime = 0,
		},
		highlights = {},
		topLevelObjects = {},
		errorReason = nil,
		cancel = function() end,
	}
	for _, guiObject in ipairs(guiObjects) do
		local previousGuiObject
		while guiObject ~= nil and guiObject:IsA("GuiObject") do
			if not v.hitCountMap[guiObject] then
				v.hitCountMap[guiObject] = {
					raycastHits = 0,
					children = {},
				}
			end
			v.hitCountMap[guiObject].raycastHits += 1
			if previousGuiObject then
				v.hitCountMap[guiObject].children[previousGuiObject] = true
			end

			previousGuiObject = guiObject
			guiObject = guiObject.Parent
		end

		if previousGuiObject then
			v.topLevelObjects[previousGuiObject] = (v.topLevelObjects[previousGuiObject] or 0) + 1
		end
	end

	return v
end

function interpretAndExtractItemsFromInstanceForPreciseSelection(instance)
	local v = {
		extractedAssets = {
			Package = {},
			Model = {},
			Image = {},
			Mesh = {},
			Text = {},
			Video = {},
		},
		extractedPlayers = {},
		cancel = function() end,
		stats = {
			hitCountMapSize = 0,
			topLevelObjectsSize = 0,
			instancesTraversed = 0,
			traversalTaskListSize = 0,
			traversalTasksCompleted = 0,
			playersCount = 0,
			resumptionCount = 0,
			wallTime = 0,
			computeTime = 0,
			raycastTargetCount = 0,
			raycastCompletedCount = 0,
			raycastResumptionCount = 0,
			raycastComputeTime = 0,
		},
	}

	v.computation = coroutine.create(function() end)

	if not instance then
		return v
	end

	local v2 = {}
	local function fn(p) -- 2 equivalent calls inferred from this helper
		local assetIdsFromInstance = extractAssetIdsFromInstance(p)
		if assetIdsFromInstance then
			mutateMergeExtractedAssets(v2, v.extractedAssets, assetIdsFromInstance)
		end
		v.stats.instancesTraversed += 1
	end

	local playerCharacterReferenceToPlayerMap = createPlayerCharacterReferenceToPlayerMap(Players:GetPlayers())

	local instance2 = instance
	while
		instance2 ~= nil
		and (
			instance2:IsA("PVInstance")
			or instance2:IsA("Accessory")
			or instance2:IsA("GuiObject")
			or instance2:IsA("FaceInstance")
		)
		and instance2 ~= workspace
	do
		if playerCharacterReferenceToPlayerMap[instance2] ~= nil then
			table.insert(v.extractedPlayers, {
				player = playerCharacterReferenceToPlayerMap[instance2],
				count = 1,
			})
			return v
		end
		fn(instance2) -- inferred equivalent call

		instance2 = instance2.Parent
	end

	local children = instance:GetChildren()
	for _, child in ipairs(children) do
		fn(child) -- inferred equivalent call
	end

	return v
end

function extractItemsFromInterpretations(list, callback)
	local flag = false

	local itemsFromInterpretations = {
		extractedAssets = {
			Package = {},
			Model = {},
			Image = {},
			Mesh = {},
			Text = {},
			Video = {},
		},
		extractedPlayers = {},
		cancel = function()
			flag = true
		end,
		stats = {
			hitCountMapSize = 0,
			topLevelObjectsSize = 0,
			instancesTraversed = 0,
			traversalTaskListSize = 0,
			traversalTasksCompleted = 0,
			playersCount = 0,
			resumptionCount = 0,
			wallTime = 0,
			computeTime = 0,
			raycastTargetCount = 0,
			raycastCompletedCount = 0,
			raycastResumptionCount = 0,
			raycastComputeTime = 0,
		},
	}
	itemsFromInterpretations.computation = coroutine.create(function()
		callback(itemsFromInterpretations)
	end)
	for _, item in ipairs(list) do
		item.cancel()
		itemsFromInterpretations.stats.raycastTargetCount += item.stats.targetCount
		itemsFromInterpretations.stats.raycastCompletedCount += item.stats.completedCount
		itemsFromInterpretations.stats.raycastResumptionCount += item.stats.resumptionCount
		itemsFromInterpretations.stats.raycastComputeTime += item.stats.computeTime
	end

	local startTime = os.clock()

	local dict = {}
	local items = {}
	for _, item in ipairs(list) do
		for k, hitCount in pairs(item.hitCountMap) do
			if not dict[k] then
				dict[k] = {
					raycastHits = 0,
					children = {},
				}
				itemsFromInterpretations.stats.hitCountMapSize += 1
			end
			dict[k].raycastHits += hitCount.raycastHits
			for k2, _ in pairs(hitCount.children) do
				dict[k].children[k2] = true
			end
		end
		for k, topLevelObject in pairs(item.topLevelObjects) do
			local item2 = items[k]
			if not item2 then
				itemsFromInterpretations.stats.topLevelObjectsSize += 1
			end
			items[k] = (item2 or 0) + topLevelObject
		end
	end

	local traversalTaskList, extractedPlayers = createTraversalTaskList(dict, items)

	itemsFromInterpretations.extractedPlayers = extractedPlayers
	itemsFromInterpretations.stats.playersCount = #extractedPlayers

	itemsFromInterpretations.stats.wallTime = os.clock() - startTime
	itemsFromInterpretations.stats.traversalTaskListSize = #traversalTaskList

	itemsFromInterpretations.computation = coroutine.create(function()
		local startTime = os.clock()
		local lastTime = os.clock()
		local function fn(): boolean -- 2 equivalent calls inferred from this helper
			return lastTime + 1 / 90 < os.clock()
		end
		local function fn2() -- 2 equivalent calls inferred from this helper
			itemsFromInterpretations.stats.computeTime += os.clock() - lastTime
			task.wait()
			lastTime = os.clock()
			itemsFromInterpretations.stats.resumptionCount += 1
		end

		local v = {}
		local set = {}
		for _, traversalTask in ipairs(traversalTaskList) do
			local list = {}
			local list2 = {}
			local instance = traversalTask.instance
			table.insert(list, instance)
			while #list > 0 do
				if fn() then -- inferred equivalent call
					fn2() -- inferred equivalent call
					if flag then
						itemsFromInterpretations.stats.wallTime += os.clock() - startTime
						callback(itemsFromInterpretations)
						return
					end
				end

				local instance2 = table.remove(list)

				if set[instance2] then
					continue
				end

				table.insert(list2, instance2)

				local children = instance2:GetChildren()
				local list3 = {}
				for _, child in pairs(children) do
					table.insert(list3, {
						child,
						if dict[child] then dict[child].raycastHits else 0,
					})
				end

				table.sort(list3, descendingOrderBySecondElement)

				for _, item in ipairs(list3) do
					table.insert(list, item[1])
				end

				set[instance2] = true
			end

			while #list2 > 0 do
				if fn() then -- inferred equivalent call
					fn2() -- inferred equivalent call
					if flag then
						itemsFromInterpretations.stats.wallTime += os.clock() - startTime
						callback(itemsFromInterpretations)
						return
					end
				end
				local v2 = table.remove(list2)

				local assetIdsFromInstance = extractAssetIdsFromInstance(v2)
				if assetIdsFromInstance then
					mutateMergeExtractedAssets(v, itemsFromInterpretations.extractedAssets, assetIdsFromInstance)
				end
				itemsFromInterpretations.stats.instancesTraversed += 1
			end
			itemsFromInterpretations.stats.traversalTasksCompleted += 1
		end

		itemsFromInterpretations.stats.wallTime += os.clock() - startTime
		itemsFromInterpretations.stats.computeTime += os.clock() - lastTime
		callback(itemsFromInterpretations)
	end)

	return itemsFromInterpretations
end

return {
	interpretAnnotation = interpretAnnotation,
	extractItemsFromInterpretations = extractItemsFromInterpretations,
	interpretInstanceListForGUIObjects = interpretInstanceListForGUIObjects,
	interpretAndExtractItemsFromInstanceForPreciseSelection = interpretAndExtractItemsFromInstanceForPreciseSelection,

	__setRandomGenerator = function(p)
		random = p
	end,
}