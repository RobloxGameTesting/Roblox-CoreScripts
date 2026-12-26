local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")

local Types = require(RecycledInlineLayout.Types)

local flag = not not _G.__DEV__

local object = setmetatable({}, { __mode = "k" })

local function warnUndeclared(definition, props)
	local inherit = definition.inherit
	for k in props do
		if definition.props[k] == nil and (not inherit or not table.find(inherit, k)) then
			local v = object[definition]
			if v == nil then
				v = {}
				object[definition] = v
			end
			if not v[k] then
				v[k] = true
				warn(`RecycledInlineLayout: {definition.name} has no prop "{k}", so it's ignored`)
			end
		end
	end
end

local function splitKey(p)
	if p == nil then
		return nil, table.freeze({})
	end
	local key = p.key
	if key == nil then
		return nil, table.freeze(table.clone(p))
	end
	local clone = table.clone(p)
	clone.key = nil
	return tostring(key), table.freeze(clone)
end

local function createLeafElement(definition, p)
	local key, props = splitKey(p)
	if flag then
		warnUndeclared(definition, props)
	end
	return table.freeze({
		type = "Leaf",
		definition = definition,
		key = key,
		props = props,
	})
end

local function createSpanElement(definition, p, options)
	local key, props = splitKey(p)
	if flag then
		warnUndeclared(definition, props)
	end
	return table.freeze({
		type = "Span",
		definition = definition,
		key = key,
		props = props,
		children = table.freeze(table.clone(options or {})),
	})
end

return {
	createLeafElement = createLeafElement,
	createSpanElement = createSpanElement,
}