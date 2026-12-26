local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")

local Types = require(RecycledInlineLayout.Types)
local isElement = require(RecycledInlineLayout.Definitions.isElement)
local warnOnce = require(RecycledInlineLayout.Utils.warnOnce)

local function inheritProps(item, spans)
	local clone = table.clone(item.props)
	for i = #spans, 1, -1 do
		local span = spans[i]
		for _, key in span.definition.inherit do
			if clone[key] == nil and item.definition.props[key] ~= nil then
				clone[key] = span.props[key]
			end
		end
	end
	return clone
end

local function resolveLayoutProps(definition, props, callback)
	for k, v in definition.props do
		if v.layout ~= "none" and props[k] ~= nil then
			props[k] = callback(props[k])
		end
	end
end

local function flatten(items, callback)
	local result = {}

	local function visit(node, p: string?, spans)
		for k, item in node do
			if not isElement(item) then
				local text = if p then `{p}.{k}` else tostring(k)
				warnOnce(
					`RecycledInlineLayout: element {text} isn't a RecycledInlineLayout Element, so it's skipped. Build Elements with its Leaf and Span constructors, such as Text and Link: the old InlineLayout's elements can't be mixed in.`
				)
			elseif item.type == "HardBreak" then
				table.insert(result, item)
			else
				local key = item.key or tostring(k)
				local key2 = if p then `{p}.{key}` else key
				if item.type == "Span" then
					local clone = table.clone(spans)
					table.insert(clone, table.freeze({ key = key2, definition = item.definition, props = item.props }))
					visit(item.children, key2, clone)
				else
					local props = inheritProps(item, spans)
					resolveLayoutProps(item.definition, props, callback)
					table.insert(result, {
						type = "Leaf",
						key = key2,
						definition = item.definition,
						props = props,
						spans = spans,
					})
				end
			end
		end
	end

	visit(items, nil, {})
	return result
end

return flatten