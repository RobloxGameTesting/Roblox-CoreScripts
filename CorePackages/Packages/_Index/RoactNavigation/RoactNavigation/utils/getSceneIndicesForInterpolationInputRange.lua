-- 1 of 2 functions is the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and takes its names from there; others: the main chunk

local parent = script.Parent.Parent.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Array = LuauPolyfill.Array

local function getSceneIndicesForInterpolationInputRange(props)
	local scene = props.scene
	local scenes = props.scenes

	local index = scene.index
	local lastSceneIndexInScenes = #scenes
	if not scenes[lastSceneIndexInScenes].isActive then
		local currentSceneIndexInScenes = Array.indexOf(scenes, scene)

		local targetSceneIndexInScenes
		for i, iScene in scenes do
			if iScene.isActive then
				targetSceneIndexInScenes = i
				break
			end
		end

		local targetSceneIndex = scenes[targetSceneIndexInScenes].index
		local lastSceneIndex = scenes[lastSceneIndexInScenes].index

		if index ~= targetSceneIndex and currentSceneIndexInScenes == lastSceneIndexInScenes then
			return {
				first = math.min(targetSceneIndex, index - 1),
				last = index + 1,
			}
		end
		if index == targetSceneIndex and currentSceneIndexInScenes == targetSceneIndexInScenes then
			return {
				first = index - 1,
				last = math.max(lastSceneIndex, index + 1),
			}
		end
		if index == targetSceneIndex or targetSceneIndexInScenes < currentSceneIndexInScenes then
			return nil
		end
	end

	return {
		first = index - 1,
		last = index + 1,
	}
end

return getSceneIndicesForInterpolationInputRange