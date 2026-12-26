-- 1 of 1 functions is the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and takes its names from there

local function toThrow(fn, errorString: string?, isPattern: boolean?)
	local ok, result = pcall(fn)

	if not ok then
		if typeof(errorString) == "string" then
			local resultErrorString
			if typeof(result) == "string" then
				resultErrorString = result
			elseif typeof(result) == "table" and typeof(result.message) == "string" then
				resultErrorString = result.message
			end

			if resultErrorString == nil then
				return {
					pass = false,
					message = string.format(
						"Matcher Error:\nExpected function to throw a string or an Error object, but it threw an error of type '%s'.\nYou may wish to use `pcall` instead and run custom expectations on the returned error",
						typeof(result)
					),
				}
			end
			if resultErrorString:find(errorString, 1, not isPattern) ~= nil then
				return {
					pass = true,
					message = string.format(
						"Expected function not to throw with '%s'",
						errorString
					),
				}
			end

			return {
				pass = false,
				message = string.format(
					"Expected function to throw with\n'%s'\nbut threw\n'%s'\ninstead",
					errorString,
					resultErrorString
				),
			}
		end

		return {
			pass = true,
			message = "Expected function not to throw",
		}
	end

	return { pass = false, message = "Expected function to throw" }
end

return toThrow