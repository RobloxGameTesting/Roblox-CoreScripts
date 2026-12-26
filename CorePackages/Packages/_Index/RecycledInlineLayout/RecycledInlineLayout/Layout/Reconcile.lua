local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")

local Types = require(RecycledInlineLayout.Types)
local flatten = require(RecycledInlineLayout.Layout.flatten)

local function sameSpans(spans, spans2): boolean
	if #spans ~= #spans2 then
		return false
	end
	for k, span in spans do
		local span2 = spans2[k]
		if span.key ~= span2.key or span.definition ~= span2.definition then
			return false
		end
	end
	return true
end

local function leafNeedsRelayout(data, data2): boolean
	if data.key ~= data2.key or data.definition ~= data2.definition or not sameSpans(data.spans, data2.spans) then
		return true
	end
	for k, v in data2.definition.props do
		if v.layout ~= "none" and not v.equals(data.props[k], data2.props[k]) then
			return true
		end
	end
	return false
end

local function needsRelayout(list, list2): boolean
	if #list ~= #list2 then
		return true
	end
	for k, item in list2 do
		local item2 = list[k]
		if item.type ~= item2.type then
			return true
		end
		if item.type == "Leaf" and leafNeedsRelayout(item2, item) then
			return true
		end
	end
	return false
end

local function propsMatch(props, props2, props3): boolean
	for k, item in props do
		if item.delivery == "callback" then
			if (props2[k] == nil) ~= (props3[k] == nil) then
				return false
			end
		elseif not item.equals(props2[k], props3[k]) then
			return false
		end
	end
	return true
end

local function sameContent(list, items): boolean
	if needsRelayout(list, items) then
		return false
	end
	for k, item in items do
		if item.type == "Leaf" then
			local item2 = list[k]
			if not propsMatch(item.definition.props, item2.props, item.props) then
				return false
			end
			for k2, span in item.spans do
				local span2 = item2.spans[k2]

				if span2.props ~= span.props and not propsMatch(span.definition.props, span2.props, span.props) then
					return false
				end
			end
		end
	end
	return true
end

local function rebind(data, items)
	local dict = {}
	local spans = {}
	for _, item in items do
		if item.type == "Leaf" then
			dict[item.key] = item
			for _, span in item.spans do
				spans[span.key] = span
			end
		end
	end

	local fragments = table.create(#data.fragments)
	for k, fragment in data.fragments do
		local entry = dict[fragment.leafKey]

		assert(entry ~= nil, `Reconcile.rebind: no Leaf for Fragment {fragment.key}; a merged layout can't be rebound`)
		local clone = table.clone(entry.props)
		for k2, v in entry.definition.props do
			if v.layout == "split" then
				clone[k2] = fragment.props[k2]
			end
		end
		local clone2 = table.clone(fragment)
		clone2.props = clone
		clone2.spans = entry.spans
		fragments[k] = clone2
	end

	local decorations = table.create(#data.decorations)
	for k, decoration in data.decorations do
		local clone = table.clone(decoration)
		clone.span = spans[decoration.span.key]
		decorations[k] = clone
	end

	return {
		fragments = fragments,
		decorations = decorations,
		height = data.height,
		contentWidth = data.contentWidth,
		wrapped = data.wrapped,
		naturalWidth = data.naturalWidth,
	}
end

return {
	needsRelayout = needsRelayout,
	sameContent = sameContent,
	rebind = rebind,
}