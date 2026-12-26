local parent = script:FindFirstAncestor("Markdown").Parent

local SafeFlags = require(parent.SafeFlags)

local Flags = {
	FFlagMarkdownUseRobloxProfileParser = SafeFlags.createGetFFlag("MarkdownUseRobloxProfileParser")(),

	FFlagMarkdownDefaultRobloxProfile = SafeFlags.createGetFFlag("MarkdownDefaultRobloxProfile")(),

	FFlagMarkdownCommonMarkTables = SafeFlags.createGetFFlag("MarkdownCommonMarkTables")(),

	FFlagMarkdownFormattingTags = SafeFlags.createGetFFlag("MarkdownFormattingTags")(),
}

local dict = {
	FFlagMarkdownRecycledInlineLayout = SafeFlags.createGetFFlag("MarkdownRecycledInlineLayout")(),
}

setmetatable(Flags, {
	__index = function(self, key)
		local v = dict[key]
		if v == nil then
			return nil
		end
		if v and not require(parent.RecycledInlineLayout).isSupported then
			warn(`Markdown: {key} reads as off: RecycledInlineLayout needs FFlagViewRecyclerReact08.`)
			v = false
		end
		rawset(self, key, v)
		return v
	end,
})

return Flags