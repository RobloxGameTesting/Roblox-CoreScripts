local InlineRichText = script:FindFirstAncestor("InlineRichText")
local parent = InlineRichText.Parent

local Cryo = require(parent.Cryo)
local Types = require(InlineRichText.Types)

local function EngineTagRenderer(p, p2)
	local v = {
		name = p.name,
		attributes = p.attributes,
	}
	local result = p2.processChildren(p, p2)

	return Cryo.List.map(result, function(p)
		return {
			text = p.text,
			engineTags = Cryo.List.join(p.engineTags, { v }),
		}
	end)
end

return EngineTagRenderer