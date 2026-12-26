local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local t = require(parent.t)

local displayText = t.interface({
	text = t.string,
	locale = t.optional(t.string),
})

return {
	isValid = t.interface({
		fallbackText = t.string,
		displayText = displayText,
		translatedText = t.optional(displayText),
		originalText = t.optional(displayText),
		wasRewritten = t.boolean,
	}),
	isValidDraft = t.strictInterface({ text = t.string }),
}