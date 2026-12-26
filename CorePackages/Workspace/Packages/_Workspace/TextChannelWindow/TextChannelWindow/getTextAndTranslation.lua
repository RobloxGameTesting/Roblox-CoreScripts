local parent = script.Parent.Parent
local getFFlagExpChatProtectedChatInternalAPIs = require(parent.SharedFlags).getFFlagExpChatProtectedChatInternalAPIs
local isWhitespaceOnly = require(script.Parent.isWhitespaceOnly)

local function getTextAndTranslation(data)
	local v = if getFFlagExpChatProtectedChatInternalAPIs() then data.TextInternal else data.Text
	local v2
	if getFFlagExpChatProtectedChatInternalAPIs() then
		v2 = data.TranslationInternal
	else
		v2 = data.Translation
	end

	if not v or isWhitespaceOnly(v) then
		v = ""
	end

	if data.WasRewritten and data.RewrittenText and not isWhitespaceOnly(data.RewrittenText) then
		local rewrittenTranslation = data.RewrittenTranslation
		return
			data.RewrittenText,
			if rewrittenTranslation and rewrittenTranslation ~= "" then rewrittenTranslation else nil
	end

	return v, if v2 and v2 ~= "" then v2 else nil
end

return getTextAndTranslation