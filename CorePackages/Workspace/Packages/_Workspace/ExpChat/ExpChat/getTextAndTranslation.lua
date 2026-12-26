local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local isWhiteSpaceOnly = require(ExpChat.isWhiteSpaceOnly)
local SharedFlags = require(parent.SharedFlags)
local getFFlagExpChatProtectedChatInternalAPIs = SharedFlags.getFFlagExpChatProtectedChatInternalAPIs

return function(data)
	local v = ""
	local v2 = ""

	local v3
	if data then
		v3 = if getFFlagExpChatProtectedChatInternalAPIs() then data.TextInternal else data.Text
	end

	if v3 and not isWhiteSpaceOnly(v3) then
		v = v3
		if getFFlagExpChatProtectedChatInternalAPIs() then
			v2 = data.TranslationInternal
		else
			v2 = data.Translation
		end
	end
	local wasRewritten = if data then data.WasRewritten else false
	if wasRewritten and data.RewrittenText and not isWhiteSpaceOnly(data.RewrittenText) then
		v = data.RewrittenText
		v2 = data.RewrittenTranslation
	end

	return v, v2
end