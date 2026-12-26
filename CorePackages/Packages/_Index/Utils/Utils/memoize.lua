local parent = script.Parent.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean
local WeakMap = LuauPolyfill.WeakMap

local Memoize = {}

function Memoize.memoize1(callback)
	local weakMap = WeakMap.new()

	return function(p)
		local result = weakMap:get(p)
		if result == nil then
			local result2 = callback(p)

			weakMap:set(p, result2)
			return result2
		end
		return result
	end
end

function Memoize.memoize2(callback)
	local weakMap = WeakMap.new()

	return function(p, p2)
		local result = weakMap:get(p)
		if not Boolean.toJSBoolean(result) then
			local weakMap2 = WeakMap.new()
			weakMap:set(p, weakMap2)

			local result2 = callback(p, p2)

			weakMap2:set(p2, result2)
			return result2
		end
		local result2 = result:get(p2)
		if result2 == nil then
			local result3 = callback(p, p2)

			result:set(p2, result3)
			return result3
		end
		return result2
	end
end

function Memoize.memoize3(callback)
	local weakMap = WeakMap.new()

	return function(p, p2, p3)
		local result = weakMap:get(p)
		if not Boolean.toJSBoolean(result) then
			local weakMap2 = WeakMap.new()
			weakMap:set(p, weakMap2)
			local weakMap3 = WeakMap.new()
			weakMap2:set(p2, weakMap3)

			local result2 = callback(p, p2, p3)

			weakMap3:set(p3, result2)
			return result2
		end
		local result2 = result:get(p2)
		if not Boolean.toJSBoolean(result2) then
			local weakMap2 = WeakMap.new()
			result:set(p2, weakMap2)

			local result3 = callback(p, p2, p3)

			weakMap2:set(p3, result3)
			return result3
		end
		local result3 = result2:get(p3)
		if result3 == nil then
			local result4 = callback(p, p2, p3)

			result2:set(p3, result4)
			return result4
		end
		return result3
	end
end

function Memoize.memoize4(callback)
	local weakMap = WeakMap.new()

	return function(p, p2, p3, p4)
		local result = weakMap:get(p)
		if not Boolean.toJSBoolean(result) then
			local weakMap2 = WeakMap.new()
			weakMap:set(p, weakMap2)
			local weakMap3 = WeakMap.new()
			weakMap2:set(p2, weakMap3)
			local weakMap4 = WeakMap.new()
			weakMap3:set(p3, weakMap4)

			local result2 = callback(p, p2, p3, p4)

			weakMap4:set(p4, result2)
			return result2
		end
		local result2 = result:get(p2)
		if not Boolean.toJSBoolean(result2) then
			local weakMap2 = WeakMap.new()
			result:set(p2, weakMap2)
			local weakMap3 = WeakMap.new()
			weakMap2:set(p3, weakMap3)

			local result3 = callback(p, p2, p3, p4)

			weakMap3:set(p4, result3)
			return result3
		end
		local result3 = result2:get(p3)
		if not Boolean.toJSBoolean(result3) then
			local weakMap2 = WeakMap.new()

			result2:set(p3, weakMap2)

			local result4 = callback(p, p2, p3, p4)

			weakMap2:set(p4, result4)
			return result4
		end
		local result4 = result3:get(p4)
		if result4 == nil then
			local result5 = callback(p, p2, p3, p4)

			result3:set(p4, result5)
			return result5
		end
		return result4
	end
end

function Memoize.memoize5(callback)
	local weakMap = WeakMap.new()

	return function(p, p2, p3, p4, p5)
		local result = weakMap:get(p)
		if not Boolean.toJSBoolean(result) then
			local weakMap2 = WeakMap.new()
			weakMap:set(p, weakMap2)
			local weakMap3 = WeakMap.new()
			weakMap2:set(p2, weakMap3)
			local weakMap4 = WeakMap.new()
			weakMap3:set(p3, weakMap4)
			local weakMap5 = WeakMap.new()
			weakMap4:set(p4, weakMap5)

			local result2 = callback(p, p2, p3, p4, p5)

			weakMap5:set(p5, result2)
			return result2
		end
		local result2 = result:get(p2)
		if not Boolean.toJSBoolean(result2) then
			local weakMap2 = WeakMap.new()
			result:set(p2, weakMap2)
			local weakMap3 = WeakMap.new()
			weakMap2:set(p3, weakMap3)
			local weakMap4 = WeakMap.new()
			weakMap3:set(p4, weakMap4)

			local result3 = callback(p, p2, p3, p4, p5)

			weakMap4:set(p5, result3)
			return result3
		end
		local result3 = result2:get(p3)
		if not Boolean.toJSBoolean(result3) then
			local weakMap2 = WeakMap.new()
			result2:set(p3, weakMap2)
			local weakMap3 = WeakMap.new()
			weakMap2:set(p4, weakMap3)

			local result4 = callback(p, p2, p3, p4, p5)

			weakMap3:set(p5, result4)
			return result4
		end
		local result4 = result3:get(p4)
		if not Boolean.toJSBoolean(result4) then
			local weakMap2 = WeakMap.new()
			result3:set(p4, weakMap2)

			local result5 = callback(p, p2, p3, p4, p5)

			weakMap2:set(p5, result5)
			return result5
		end
		local result5 = result4:get(p5)
		if result5 == nil then
			local result6 = callback(p, p2, p3, p4, p5)

			result4:set(p5, result6)
			return result6
		end
		return result5
	end
end

local weakMap = WeakMap.new()
function Memoize.memoize2of4(callback)
	return function(p, p2, p3, p4)
		local result = weakMap:get(p)
		if not Boolean.toJSBoolean(result) then
			local weakMap2 = WeakMap.new()
			weakMap:set(p, weakMap2)

			local result2 = callback(p, p2, p3, p4)

			weakMap2:set(p2, result2)
			return result2
		end
		local result2 = result:get(p2)
		if result2 == nil then
			local result3 = callback(p, p2, p3, p4)

			result:set(p2, result3)
			return result3
		end
		return result2
	end
end

return Memoize