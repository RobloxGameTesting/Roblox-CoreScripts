local function hasOwnProperty(instance, key): boolean
	return instance[key] ~= nil
end

return hasOwnProperty