local Config = {}

function Config.new(defaultConfig)
	local data = {}
	data.defaultConfig = defaultConfig
	data.defaultConfigKeys = {}

	for defaultConfigKey in pairs(defaultConfig) do
		table.insert(data.defaultConfigKeys, defaultConfigKey)
	end

	data._currentConfig = setmetatable({}, {
		__index = function(self, key)
			local message = ("Invalid global configuration key %q. Valid configuration keys are: %s"):format(
				tostring(key),
				table.concat(data.defaultConfigKeys, ", ")
			)

			error(message, 3)
		end,
	})

	function data.set(...)
		return Config.set(data, ...)
	end

	function data.get(...)
		return Config.get(data, ...)
	end

	function data.scoped(...)
		return Config.scoped(data, ...)
	end

	data.set(defaultConfig)

	return data
end

function Config.set(self, items)
	local keys = {}
	local texts = {}

	for key, item in pairs(items) do
		if self.defaultConfig[key] == nil then
			table.insert(keys, key)
		elseif typeof(item) ~= "boolean" then
			table.insert(texts, tostring(key) .. " (type " .. typeof(item) .. ")")
		else
			self._currentConfig[key] = item
		end
	end
	if next(keys) ~= nil then
		local message = ("Invalid global configuration keys %s. Valid configuration keys are: %s"):format(
			table.concat(keys, ", "),
			table.concat(self.defaultConfigKeys, ", ")
		)

		error(message, 3)
	end

	if next(texts) ~= nil then
		local message = ("Invalid global configuration types for keys %s. All configuration values must be boolean."):format(
			table.concat(texts, ", ")
		)

		error(message, 3)
	end
end

function Config.get(self)
	return self._currentConfig
end

return Config