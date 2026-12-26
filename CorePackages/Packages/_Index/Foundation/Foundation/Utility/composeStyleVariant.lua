local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local Dash = require(parent.Dash)

local Types = require(Foundation.Components.Types)

local function tagToTable(tag) -- 2 equivalent calls inferred from this helper
	if type(tag) == "string" then
		return { [tag] = true }
	end
	return tag
end

local function mergeTags(tag, tag2)
	if not tag then
		return tag2
	end
	if not tag2 then
		return tag
	elseif type(tag) == "table" or type(tag2) == "table" then
		local result = tagToTable(tag) -- inferred equivalent call
		local result2 = tagToTable(tag2) -- inferred equivalent call
		return Dash.join(result, result2)
	end

	return `{tag} {tag2}`
end

local function mergeProps(p, item) -- 1 equivalent call inferred from this helper
	local joined = Dash.join(p, item)
	joined.tag = mergeTags(p.tag, item.tag)
	return joined
end

function composeStyleVariant(p, ...)
	local copy = Dash.copy(p)
	Dash.forEachArgs(function(items)
		if items == nil then
			return
		end
		for k, item in items do
			copy[k] = mergeProps(copy[k] or {}, item) -- inferred equivalent call
		end
	end, ...)
	return copy
end

return composeStyleVariant