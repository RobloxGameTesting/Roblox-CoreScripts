local function isLayeredClothing(instance): Instance?
	return instance:FindFirstChildWhichIsA("WrapLayer", true)
end

return isLayeredClothing