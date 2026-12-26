-- 2 of 2 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local isNillish = require(script.Parent.Parent.luaUtils.isNillish).isNillish

local function instanceOf(subject, super)
	if isNillish(subject) then
		return false
	end

	if typeof(subject) ~= "table" or typeof(super) ~= "table" then
		return false
	end

	if super.new ~= nil and subject.new == super.new then
		return true
	end

	local mt = getmetatable(subject)
	while true do
		if typeof(mt) ~= "table" then
			return false
		end
		if mt.__index == super then
			return true
		end

		local prevMT = mt
		mt = getmetatable(mt.__index)
		if prevMT == mt then
			return false
		end
	end
end

return function(subject, super)
	return instanceOf(subject, super)
end