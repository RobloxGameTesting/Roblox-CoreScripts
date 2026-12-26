-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local deepEqual = require(script.Parent.Parent.luaUtils.deepEqual)
local deepContains = require(script.Parent.Parent.luaUtils.deepContains)

local function toArrayEqual(arrA, arrB, looseEquals)
	if #arrA ~= #arrB then
		return {
			pass = false,
			message = ("Expected array length %s / got length %s"):format(
				tostring(#arrA),
				tostring(#arrB)
			),
		}
	end

	for i = 1, #arrA do
		local innerMessage

		if looseEquals then
			local success
			success, innerMessage = deepContains(arrA[i], arrB[i])
			if success then
				continue
			end
		else
			local success
			success, innerMessage = deepEqual(arrA[i], arrB[i])
			if success then
				continue
			end
		end

		local message = innerMessage:gsub("{1}", ("{1}[%s]"):format(tostring(i)))
			:gsub("{2}", ("{2}[%s]"):format(tostring(i)))

		return {
			pass = false,
			message = message,
		}
	end

	return { pass = true, message = "" }
end

return toArrayEqual