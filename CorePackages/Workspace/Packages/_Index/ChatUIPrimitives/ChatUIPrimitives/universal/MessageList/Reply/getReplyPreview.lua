local projectMessageEnvelope = require(script.Parent.Parent.projectMessageEnvelope)

local function getReference(node) -- 2 equivalent calls inferred from this helper
	local repliesTo = node.repliesTo
	return if repliesTo ~= nil then repliesTo[1] else nil
end

local function getReplyText(p) -- 1 equivalent call inferred from this helper
	local reference = getReference(p) -- inferred equivalent call
	local preview = if reference ~= nil then reference.preview else nil
	if preview == nil or preview.fallbackText == "" then
		return nil
	end
	return preview.fallbackText
end

local function getReplyLabel(p)
	local reference = getReference(p) -- inferred equivalent call
	if reference == nil or getReplyText(p) == nil then -- inferred equivalent call
		return nil
	end
	local label = reference.label
	return if label ~= nil and label ~= "" then label else nil
end

return {
	getReplyText = getReplyText,
	getReplyLabel = getReplyLabel,
}