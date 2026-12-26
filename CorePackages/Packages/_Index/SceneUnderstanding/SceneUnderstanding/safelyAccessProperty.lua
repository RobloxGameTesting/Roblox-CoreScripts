local function safelyAccessProperty(instance, key: string, value)
	local success, result = pcall(function()
		return instance[key]
	end)
	return if success then result else value
end

return safelyAccessProperty