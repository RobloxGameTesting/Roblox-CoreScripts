local currentCallback

local function register(callback)
	currentCallback = callback
	return function()
		if currentCallback == callback then
			currentCallback = nil
		end
	end
end

local function get()
	return currentCallback
end

return {
	register = register,
	get = get,
}