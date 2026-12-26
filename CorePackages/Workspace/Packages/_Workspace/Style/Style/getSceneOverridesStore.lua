local sceneOverrides
local list = {}

local sceneOverridesStore = {
	getSceneOverrides = function()
		return sceneOverrides
	end,
	setSceneOverrides = function(sceneOverrides2)
		sceneOverrides = sceneOverrides2
		for _, item in list do
			item(sceneOverrides2)
		end
	end,
	subscribe = function(p)
		table.insert(list, p)
		return function()
			local index = table.find(list, p)
			if index then
				table.remove(list, index)
			end
		end
	end,
}

local function getSceneOverridesStore()
	return sceneOverridesStore
end

return getSceneOverridesStore