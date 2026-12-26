local Package = script.Parent.Parent
local MagicMock = require(Package.MagicMock)
local Spy = require(Package.Spy)
local getCalls = require(Package.getCalls)

return function(p, value)
	local v = MagicMock.is(p) or Spy.is(p)
	if not v then
		return {
			pass = false,
			message = string.format(
				"expect(mock) must be a MagicMock or Spy when .toHaveBeenCalled is used. Given %s instead",
				tostring(p)
			),
		}
	end

	local len = #getCalls(p)
	local pass, message

	if value then
		local flag = type(value) == "number" and value > 0 and value % 1 == 0
		if not flag then
			return {
				pass = false,
				message = string.format(
					"expectedTimesCalled must be a positive integer. Given %s instead.",
					tostring(value)
				),
			}
		end

		pass = value == len
		message = pass and string.format("Expected %s to not have been called exactly %d times.", tostring(p), value)
			or string.format(
				"Expected %s to have been called %d times. Was called %d times instead.",
				tostring(p),
				value,
				len
			)
	else
		pass = len > 0
		message = pass
			and string.format("Expected %s to never have been called. Was called %d times instead.", tostring(p), len)
			or string.format("Expected %s to have been called at least once.", tostring(p))
	end

	return {
		pass = pass,
		message = message,
	}
end