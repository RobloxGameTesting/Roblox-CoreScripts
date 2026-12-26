-- 2 of 2 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local Object = script.Parent
local Packages = Object.Parent.Parent

local None = require(Object.None)
local ES7Types = require(Packages.ES7Types)

return function(target, source0, source1, source2, ...)
	if source0 ~= nil and typeof(source0) == "table" then
		for key, value in pairs(source0) do
			if value == None then
				target[key] = nil
			else
				target[key] = value
			end
		end
	end

	if source1 ~= nil and typeof(source1) == "table" then
		for key, value in pairs(source1) do
			if value == None then
				target[key] = nil
			else
				target[key] = value
			end
		end
	end

	if source2 ~= nil and typeof(source2) == "table" then
		for key, value in pairs(source2) do
			if value == None then
				target[key] = nil
			else
				target[key] = value
			end
		end
	end

	for index = 1, select("#", ...) do
		local rest = select(index, ...)

		if rest ~= nil and typeof(rest) == "table" then
			for key, value in pairs(rest) do
				if value == None then
					target[key] = nil
				else
					target[key] = value
				end
			end
		end
	end

	return target
end