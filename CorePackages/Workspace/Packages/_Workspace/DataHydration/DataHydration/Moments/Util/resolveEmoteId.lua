local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local MomentsTypes = require(parent.MomentsTypes)
local isCanonicalNonzeroUuid = require(script.Parent.isCanonicalNonzeroUuid)

local function normalizeName(text: string) -- 5 equivalent calls inferred from this helper
	local text2 = string.gsub(string.lower(text), "%-", "")
	if text2 == "crying" then
		return "cry"
	end
	return text2
end

local function resolveEmoteIdForReaction(items, id)
	local name = normalizeName(id) -- inferred equivalent call
	for _, item in items do
		if item.id == id then
			return item.id
		end
		if normalizeName(item.name) == name then -- inferred equivalent call
			return item.id
		end
	end

	return id
end

local function resolveOptionalEmoteIdForReaction(items, text)
	local name = normalizeName(text) -- inferred equivalent call
	for _, item in items do
		if normalizeName(item.name) == name and isCanonicalNonzeroUuid(item.id) then -- inferred equivalent call
			return item.id
		end
	end
	return nil
end

local function reactionTypeForEmoteId(items, id: string)
	for _, item in items do
		if item.id == id then
			return normalizeName(item.name) -- inferred equivalent call
		end
	end

	return id
end

return {
	resolveEmoteIdForReaction = resolveEmoteIdForReaction,
	resolveOptionalEmoteIdForReaction = resolveOptionalEmoteIdForReaction,
	reactionTypeForEmoteId = reactionTypeForEmoteId,
	normalizeName = normalizeName,
}