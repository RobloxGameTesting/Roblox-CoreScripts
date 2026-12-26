-- 4 of 4 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local function getEventManager(target)
	local listeners = {}

	local function removeListener(type_, callback) -- 1 equivalent call inferred from this helper
		local items = listeners[type_]
		local callbacks = if items then items[target] else nil

		if not callbacks then
			return
		end

		local index = table.find(callbacks, callback)
		table.remove(callbacks, index)
	end

	local function addListener(type_, callback)
		listeners[type_] = listeners[type_] or {}
		listeners[type_][target] = listeners[type_][target] or {}

		table.insert(listeners[type_][target], callback)

		return {
			remove = function()
				removeListener(type_, callback) -- inferred equivalent call
			end,
		}
	end

	return {
		addListener = addListener,
		emit = function(type_, data)
			local items = listeners[type_] or {}
			local callbacks = if items[target] then table.clone(items[target]) else nil

			if callbacks then
				for _, callback in callbacks do
					callback(data)
				end
			end
		end,
	}
end

return getEventManager