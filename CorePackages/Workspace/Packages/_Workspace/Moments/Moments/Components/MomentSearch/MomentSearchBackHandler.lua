local currentHandler

local function register(callback)
	local function handler()
		callback()
	end
	currentHandler = handler
	return function()
		if currentHandler == handler then
			currentHandler = nil
		end
	end
end

local function tryHandle(): boolean
	if currentHandler == nil then
		return false
	end
	currentHandler()
	return true
end

return {
	register = register,
	tryHandle = tryHandle,
}