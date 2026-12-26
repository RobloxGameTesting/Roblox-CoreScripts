local InlineRichText = script:FindFirstAncestor("InlineRichText")
local parent = InlineRichText.Parent

local result = require(InlineRichText.Logger):new(script.Name)
local Types = require(InlineRichText.Types)

local Cryo = require(parent.Cryo)

local function InlineCustomRenderer(p, p2)
	local inlineCustomRenderer = p2.inlineCustomRenderers[p.name]
	if not inlineCustomRenderer or typeof(inlineCustomRenderer) ~= "function" then
		result:warning(
			`Node {p.name}: No custom renderer found. For custom tags, you must provide a renderer function in the renderers prop`
		)
		return {}
	end
	return inlineCustomRenderer(
		p,
		Cryo.Dictionary.join(p2, {
			nodeProps = p2.nodeProps[p.name] or {},
		})
	)
end

return InlineCustomRenderer