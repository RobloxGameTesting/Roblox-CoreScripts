local Config = require(script.Parent.Config)

local function trimTrailingNewline(traceback) -- 2 equivalent calls inferred from this helper
	if traceback:sub(-1, -1) == "\n" then
		return traceback:sub(1, -2)
	end

	return traceback
end

return function(callback, value, p)
	if typeof(value) ~= "string" then
		error("Bad argument #2 - expected a string for the name of the library")
	end
	if typeof(p) ~= "table" then
		error("Bad argument #3 - expected a default config table for the library")
	end

	local self = {}
	local config = Config.new(p)

	function self.init(p)
		setmetatable(self, nil)

		if p then
			config.set(p)
		end

		self.Config = config.get()

		local result = callback(self.Config)
		for k, v in pairs(result) do
			self[k] = v
		end

		local trimmedTrailingNewline = trimTrailingNewline(debug.traceback()) -- inferred equivalent call
		function self.init(p2)
			if p2 == p then
				return
			end

			local trimmedTrailingNewline2 = trimTrailingNewline(debug.traceback()) -- inferred equivalent call
			warn(
				string.format(
					"%s has already been configured\nFirst init traceback:\n%s\nCurrent init traceback:\n%s",
					value,
					trimmedTrailingNewline,
					trimmedTrailingNewline2
				)
			)
		end

		if _G.__UIBLOX_TRACK_USAGE__ then
			return setmetatable(self, getmetatable(result))
		end

		return setmetatable(self, {
			__index = function(self, key)
				local message = ("%q (%s) is not a valid member of %s"):format(tostring(key), typeof(key), value)

				error(message, 2)
			end,

			__newindex = function(self, key, _)
				local message = ("%q (%s) is not a valid member of %s"):format(tostring(key), typeof(key), value)

				error(message, 2)
			end,
		})
	end

	return setmetatable(self, {
		__index = function(self, _)
			error(("You must call %s.init(config) before using it!"):format(value), 2)
		end,

		__newindex = function(self, _, _)
			error(("You must call %s.init(config) before using it!"):format(value), 2)
		end,
	})
end