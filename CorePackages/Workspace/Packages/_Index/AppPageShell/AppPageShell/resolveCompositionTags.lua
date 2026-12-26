local AppPageShell = script:FindFirstAncestor("AppPageShell")
local parent = AppPageShell.Parent

local AppComposition = require(parent.AppComposition)

local PageTypes = require(AppPageShell.PageTypes)

local CompositionTags = AppComposition.CompositionTags

local v = table.freeze({})

local function resolveCompositionTags(p)
	if p and p.enabled == false then
		return v
	end

	local v2 = p and p.layout or CompositionTags.Layout.Discovery

	return {
		root = `{CompositionTags.ContentRegion.Root} {v2}`,
		body = CompositionTags.ContentRegion.Body,
		header = CompositionTags.ContentRegion.Header,
	}
end

return resolveCompositionTags