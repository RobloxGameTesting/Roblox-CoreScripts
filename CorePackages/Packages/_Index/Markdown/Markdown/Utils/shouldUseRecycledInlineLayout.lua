local function hasCustomRenderers(options): boolean
	return next(options.Renderers or {}) ~= nil or next(options.AdditionalFeatureRenderers or {}) ~= nil
end

local function shouldUseRecycledInlineLayout(options, p): (boolean, boolean)
	if options.__inlineLayout ~= nil then
		return options.__inlineLayout == "recycled", false
	end
	if not p.FFlagMarkdownRecycledInlineLayout then
		return false, false
	end
	if options.ForceRecycledInlineLayout or not hasCustomRenderers(options) then
		return true, false
	end
	return false, options.ForceRecycledInlineLayout == nil
end

return shouldUseRecycledInlineLayout