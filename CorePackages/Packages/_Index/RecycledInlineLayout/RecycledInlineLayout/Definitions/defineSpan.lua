local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")

local PropSpec = require(RecycledInlineLayout.Definitions.PropSpec)
local Types = require(RecycledInlineLayout.Types)
local Elements = require(RecycledInlineLayout.Definitions.Elements)

local function defineSpan(options)
	local v = table.freeze({
		type = "SpanDefinition",
		name = options.name,
		props = PropSpec.normalize(options.name, options.props or {}),
		inherit = table.freeze(table.clone(options.inherit or {})),
		state = table.freeze(table.clone(options.state or {})),
		decoration = options.decoration,
	})

	local function construct(a, b)
		return Elements.createSpanElement(v, a, b)
	end

	return construct, v
end

return defineSpan