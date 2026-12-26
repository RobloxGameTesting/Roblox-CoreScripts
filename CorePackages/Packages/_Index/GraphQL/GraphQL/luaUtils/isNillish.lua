local null = require(script.Parent.null)

local function isNillish(p): boolean
	return p == nil or p == null
end

local function isNotNillish(p): boolean
	return p ~= nil and p ~= null
end

return {
	isNillish = isNillish,
	isNotNillish = isNotNillish,
}