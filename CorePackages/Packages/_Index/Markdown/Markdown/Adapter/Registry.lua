local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local AdapterTypes = require(script.Parent.AdapterTypes)
local CommonMark = require(parent.CommonMark)

local asSet = table.freeze({
	PARAGRAPH = true,
	HEADING = true,
	QUOTE = true,
})

local styleSet = table.freeze({
	BOLD = true,
	BOLD_2 = true,
	ITALIC = true,
	ITALIC_2 = true,
	UNDERLINE = true,
	STRIKE = true,
	INLINE_CODE = true,
})

local v = table.freeze({ form = "children" })
local v2 = table.freeze({ form = "drop" })

local function policyRule(kind: string, p: string) -- 2 equivalent calls inferred from this helper
	if kind == "children" then
		return v
	elseif kind == "drop" then
		return v2
	end
	error(`{p} must be "children" or "drop", not {kind}`)
end

local function commonRule(key: string, handler)
	if handler == "children" then
		return v
	elseif handler == "drop" then
		return v2
	elseif type(handler) == "function" then
		return table.freeze({ form = "handler", handler = handler })
	elseif type(handler) ~= "table" then
		error(`The rule for {key} must be "children", "drop", a function or a table`)
	end
	return nil
end

local function inlineRule(key: string, handler)
	local commonRule2 = commonRule(key, handler)
	if commonRule2 ~= nil then
		return commonRule2
	elseif handler.style ~= nil then
		if not styleSet[handler.style] then
			error(`The rule for {key} has an unknown style {handler.style}`)
		end
		return table.freeze({ form = "style", style = handler.style })
	elseif type(handler.text) == "function" then
		return table.freeze({ form = "text", text = handler.text })
	end
	error(`The inline rule for {key} needs a style or a text function`)
end

local function blockRule(key: string, handler)
	local commonRule2 = commonRule(key, handler)
	if commonRule2 ~= nil then
		return commonRule2
	elseif not asSet[handler.as] then
		error(
			`The block rule for {key} needs \`as\` a renderer block name that holds its children (PARAGRAPH, HEADING or QUOTE), not {handler.as}`
		)
	elseif handler.attributes ~= nil and type(handler.attributes) ~= "function" then
		error(`The block rule for {key} has attributes that aren't a function`)
	end
	return table.freeze({ form = "as", as = handler.as, attributes = handler.attributes })
end

local class = {}
class.__index = class

function class.new()
	return setmetatable({
		_registry = {
			inline = {},
			block = {},
			unknownInline = v,
			unknownBlock = v,
			blockInText = "flatten",
			passes = { mergeText = true, dropEmpty = true },
		},
	}, class)
end

function class:inline(key: string, handler)
	self._registry.inline[key] = inlineRule(key, handler)
end

function class:block(key: string, handler)
	self._registry.block[key] = blockRule(key, handler)
end

function class:fallback(data)
	local registry = self._registry
	if data.unknownInline ~= nil then
		registry.unknownInline = policyRule(data.unknownInline, "unknownInline") -- inferred equivalent call
	end
	if data.unknownBlock ~= nil then
		registry.unknownBlock = policyRule(data.unknownBlock, "unknownBlock") -- inferred equivalent call
	end
	local blockInText = data.blockInText
	if blockInText ~= nil then
		if blockInText ~= "flatten" and blockInText ~= "drop" then
			error(`blockInText must be "flatten" or "drop", not {blockInText}`)
		end
		registry.blockInText = blockInText
	end
end

function class:pass(kind, flag: boolean)
	local passes = self._registry.passes
	if kind == "mergeText" then
		passes.mergeText = flag
	elseif kind == "dropEmpty" then
		passes.dropEmpty = flag
	else
		error(`Unknown adapter pass {kind}`)
	end
end

local Registry = {}

function Registry.build(callback, items)
	local object = class.new()

	callback(object)
	for _, item in items do
		local extendAdapter = item.extendAdapter
		if extendAdapter ~= nil then
			extendAdapter(object)
		end
	end
	local registry = object._registry
	table.freeze(registry.inline)
	table.freeze(registry.block)
	table.freeze(registry.passes)
	return table.freeze(registry)
end

return Registry