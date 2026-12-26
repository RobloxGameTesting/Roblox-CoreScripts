-- 6 of 6 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local root = script.Parent.Parent.Parent
local Packages = root.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local Object = LuauPolyfill.Object
local TableUtilities = require(root.utils.TableUtilities)
local invariant = require(root.utils.invariant)

local function compareScenes(a, b): boolean
	if a.index == b.index then
		local delta = #a.key - #b.key
		if delta == 0 then
			return a.key < b.key
		end
		return delta < 0
	end

	return a.index < b.index
end

local function routesAreShallowEqual(a, b) -- 1 equivalent call inferred from this helper
	if not a or not b then
		return a == b
	end

	if a.key ~= b.key then
		return false
	end

	return TableUtilities.ShallowEqual(a, b)
end

local function scenesAreShallowEqual(a, b) -- 2 equivalent calls inferred from this helper
	return a.key == b.key
		and a.index == b.index
		and a.isStale == b.isStale
		and a.isActive == b.isActive
		and routesAreShallowEqual(a, b) -- inferred equivalent call
end

return function(scenes, nextState, prevState, descriptors)
	for _, scene in scenes do
		local route = scene.route
		if descriptors and descriptors[route.key] then
			scene.descriptor = descriptors[route.key]
		end
	end

	if prevState == nextState then
		return scenes
	end

	local prevScenes = {}
	local freshScenes = {}
	local staleScenes = {}

	for _, scene in scenes do
		local key = scene.key
		if scene.isStale then
			staleScenes[key] = scene
		end

		prevScenes[key] = scene
	end

	local nextKeys = {}
	local nextRoutes = nextState.routes
	if #nextRoutes > nextState.index then
		print("Warning: StackRouter provided invalid state. Index should always be the top route")
		nextRoutes = Array.slice(nextRoutes, 1, nextState.index)
	end

	for index, route in nextRoutes do
		local key = "scene_" .. route.key
		local descriptor = if descriptors then descriptors[route.key] else nil

		local scene = {
			index = index,
			isActive = false,
			isStale = false,
			key = key,
			route = route,
			descriptor = descriptor,
		}

		invariant(not nextKeys[key], "navigation.state.routes[%d].key '%s' conflicts with another route!", index, key)
		nextKeys[key] = true

		if staleScenes[key] then
			staleScenes[key] = nil
		end

		freshScenes[key] = scene
	end

	if prevState then
		local prevRoutes = prevState.routes
		if #prevRoutes > prevState.index then
			print("StackRouter provided invalid state. Index should always be the top route.")
			prevRoutes = Array.slice(prevRoutes, 1, prevState.index)
		end

		for index, route in prevRoutes do
			local key = "scene_" .. route.key

			if not freshScenes[key] then
				local lastScene
				for _, scene in scenes do
					if scene.route.key == route.key then
						lastScene = scene
						break
					end
				end

				local descriptor = descriptors[route.key]
				if lastScene then
					descriptor = lastScene.descriptor
				end

				if descriptor then
					staleScenes[key] = {
						index = index,
						isActive = false,
						isStale = true,
						key = key,
						route = route,
						descriptor = descriptor,
					}
				end
			end
		end
	end

	local nextScenes = {}

	local function mergeScene(nextScene) -- 2 equivalent calls inferred from this helper
		local key = nextScene.key
		local prevScene = prevScenes[key] or nil
		if prevScene and scenesAreShallowEqual(prevScene, nextScene) then -- inferred equivalent call
			table.insert(nextScenes, prevScene)
		else
			table.insert(nextScenes, nextScene)
		end
	end
	for _, scene in staleScenes do
		mergeScene(scene) -- inferred equivalent call
	end

	for _, scene in freshScenes do
		mergeScene(scene) -- inferred equivalent call
	end

	table.sort(nextScenes, compareScenes)

	local activeScenesCount = 0
	for index, scene in nextScenes do
		local isActive = not scene.isStale and scene.index == nextState.index
		if isActive ~= scene.isActive then
			nextScenes[index] = Object.assign(table.clone(scene), { isActive = isActive })
		end

		if isActive then
			activeScenesCount += 1
		end
	end

	invariant(activeScenesCount == 1, "There should only be one active scene, not %d", activeScenesCount)

	if #nextScenes ~= #scenes then
		return nextScenes
	end

	for index, scene in nextScenes do
		if not scenesAreShallowEqual(scenes[index], scene) then -- inferred equivalent call
			return nextScenes
		end
	end

	return scenes
end