local isEnabled = game:DefineFastFlag("DebugLuaArgCheck", false)
local isStudio = game:GetService("RunService"):IsStudio()

local ArgCheck = {}

function ArgCheck.isEnabled()
	return isEnabled or _G.__TESTEZ_RUNNING_TEST__ or isStudio
end

local function assert_(a, b) -- 10 equivalent calls inferred from this helper
	if ArgCheck.isEnabled() then
		assert(a, b)
	end
end

local function stubArgCheckFunction(): boolean
	return true
end

function ArgCheck.wrap(p)
	return if ArgCheck.isEnabled() then p else stubArgCheckFunction
end

function ArgCheck.isNonNegativeNumber(value, p)
	assert_(typeof(value) == "number" and value >= 0, string.format("expects %s to be a non-negative number!", p)) -- inferred equivalent call

	return value
end

function ArgCheck.isType(value, p, p2)
	assert_(typeof(value) == p, string.format("expects %s to be a %s! it was: %s", p2, p, typeof(value))) -- inferred equivalent call

	return value
end

function ArgCheck.isInTypes(value, list, p)
	for _, item in ipairs(list) do
		if typeof(value) == item then
			return value
		end
	end

	assert_(false, string.format("expects %s to be one of expectedTypes! it was: %s", p, typeof(value))) -- inferred equivalent call

	return value
end

function ArgCheck.isTypeOrNil(value, p, p2)
	assert_( -- inferred equivalent call
		value == nil or typeof(value) == p,
		string.format("expects %s to be a %s! it was: %s", p2, p, typeof(value))
	)

	return value
end

function ArgCheck.isNotNil(value, p)
	assert_(value ~= nil, string.format("expects %s to be not nil!", p)) -- inferred equivalent call

	return value
end

function ArgCheck.isNonEmptyString(value, p)
	assert_(typeof(value) == "string" and value ~= "", string.format("expects %s to be a non-empty string!", p)) -- inferred equivalent call

	return value
end

function ArgCheck.isEqual(actual, expected, p)
	assert_( -- inferred equivalent call
		actual == expected,
		string.format("expects %s to equal %s! it was: %s", p, tostring(expected), tostring(actual))
	)

	return actual
end

function ArgCheck.representsInteger(p, p2)
	local number = tonumber(p)
	assert_(number ~= nil, string.format("expects %s to represent a number!", p2)) -- inferred equivalent call
	assert_(number % 1 == 0, string.format("expects %s to represent an integer!", p2)) -- inferred equivalent call

	return p
end

function ArgCheck.matchesInterface(list, value, p, dict)
	if ArgCheck.isEnabled() then
		local dict2 = {
			integer = ArgCheck.representsInteger,
			nonEmptyString = ArgCheck.isNonEmptyString,
		}
		if type(value) == "string" then
			if dict and dict[value] then
				ArgCheck.matchesInterface(list, dict[value], p, dict)
			else
				local fn = dict2[value]
				if type(fn) == "function" then
					fn(list, p)
				else
					ArgCheck.isType(list, value, p)
				end
			end
		else
			ArgCheck.isType(list, "table", p)
			if value[1] ~= nil then
				for i, item in ipairs(list) do
					ArgCheck.matchesInterface(item, value[1], p .. "[" .. i .. "]", dict)
				end
			else
				for text, value2 in pairs(value) do
					if string.sub(text, 1, 1) ~= "_" then
						local text2 = p .. "." .. text
						local item = list[text]
						if value._required and value._required[text] or item ~= nil then
							ArgCheck.matchesInterface(item, value2, text2, dict)
						end
					end
				end
			end
		end
	end

	return list
end

function ArgCheck.assert(...)
	assert_(...) -- inferred equivalent call
end

return ArgCheck