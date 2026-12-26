local bindableEventQueue = require(script.Parent.bindableEventQueue)

return function(instance)
	local function createEvent(callback)
		return function(...)
			local result = callback(...)
			if instance:GetAttribute("isConnected") ~= true then
				bindableEventQueue:add(result)
			else
				instance:Fire(result)
			end
		end
	end

	return createEvent
end