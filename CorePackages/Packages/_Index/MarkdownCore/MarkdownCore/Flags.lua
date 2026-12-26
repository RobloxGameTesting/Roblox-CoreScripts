local parent = script:FindFirstAncestor("MarkdownCore").Parent

local SafeFlags = require(parent.SafeFlags)

return {
	FFlagMarkdownAssistantParity = SafeFlags.createGetFFlag("MarkdownAssistantParity")(),
	FFlagMarkdownTables = SafeFlags.createGetFFlag("MarkdownTables2")(),
	FFlagMarkdownTagFallbacks = SafeFlags.createGetFFlag("MarkdownTagFallbacks2")(),
}