-- 1 of 2 functions is the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and takes its names from there; others: the main chunk

local parent = script.Parent.Parent
local parent2 = parent.Parent
local inspect = require(parent2.LuauPolyfill).util.inspect
local arrayContains = require(script.Parent.Parent.luaUtils.arrayContains)

local function toHaveSameMembers(arrA, arrB, looseEquals)
	if #arrA ~= #arrB then
		return {
			pass = false,
			message = ("Received array length %s / expected length %s"):format(
				tostring(#arrA),
				tostring(#arrB)
			),
		}
	end

	for _, itemB in ipairs(arrB) do
		local foundItem = arrayContains(arrA, itemB, looseEquals)
		if not foundItem then
			return {
				pass = false,
				message = ("Expected item %s to be in Array %s"):format(
					inspect(itemB),
					inspect(arrA)
				),
			}
		end
	end

	return { pass = true, message = "" }
end

return toHaveSameMembers