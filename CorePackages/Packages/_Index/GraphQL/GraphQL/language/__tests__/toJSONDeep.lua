local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local Array = require(parent2.LuauPolyfill).Array

local isObjectLike = require(parent.jsutils.isObjectLike).isObjectLike

local function toJSONDeep(p)
	if not isObjectLike(p) then
		return p
	end

	if type(p.toJSON) == "function" then
		return p:toJSON()
	end

	if Array.isArray(p) then
		return Array.map(p, toJSONDeep)
	end

	local jsonDeeps = {}

	for k, v in pairs(p) do
		jsonDeeps[k] = toJSONDeep(v)
	end

	return jsonDeeps
end

return { toJSONDeep = toJSONDeep }