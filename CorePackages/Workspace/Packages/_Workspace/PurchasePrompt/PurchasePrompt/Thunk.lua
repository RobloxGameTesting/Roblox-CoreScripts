local parent = script.Parent
local Symbol = require(parent.Symbols.Symbol)

local Thunk = {}

local ThunkTag = Symbol.named("ThunkTag")

function Thunk.middleware(options)
	options = options or {}

	return function(callback, p)
		return function(callback2)
			if callback2[ThunkTag] == true then
				local optionsByRequiredService = {}

				for _, requiredService in pairs(callback2.requiredServices) do
					local option = options[requiredService]

					if option == nil then
						error(("Service with key %s is a dependency but was not provided"):format(tostring(requiredService)))
					end

					optionsByRequiredService[requiredService] = option
				end

				return callback2(p, optionsByRequiredService)
			end
			return callback(callback2)
		end
	end
end

function Thunk.new(kind, requiredServices, callback)
	assert(typeof(kind) == "string", "Bad arg #1: name must be a string")
	assert(
		requiredServices == nil or typeof(requiredServices) == "table",
		"Bad arg #2: requiredServices must be a table or nil"
	)

	assert(typeof(callback) == "function", "Bad arg #3: onInvoke must be a function")

	requiredServices = requiredServices or {}

	return setmetatable({
		[ThunkTag] = true,
		type = kind,
		requiredServices = requiredServices,
	}, {
		__call = function(self, ...)
			return callback(...)
		end,
	})
end

function Thunk.test(callback, p, dict)
	assert(
		typeof(callback) == "table" and callback[ThunkTag] == true,
		"Test Error - Bad arg #1: Must provide a valid thunk"
	)

	if #callback.requiredServices > 0 then
		for _, requiredService in ipairs(callback.requiredServices) do
			assert(
				dict[requiredService] ~= nil,
				"Test Error - Bad arg #3: Missing required service " .. tostring(requiredService)
			)
		end
	end

	return callback(p, dict)
end

return Thunk