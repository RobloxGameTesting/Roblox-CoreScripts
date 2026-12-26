local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")

local RequestType = require(PurchasePrompt.Enums.RequestType)

local text = game:DefineFastString("BlackbirdUpsellHiddenRequestTypes2", "")

local function trim(text: string): string -- 1 equivalent call inferred from this helper
	return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function matchesHiddenRequestTypeList(p, text: string): boolean
	if p == nil or p == RequestType.None then
		return false
	end

	if text == "" then
		return false
	end

	local text2 = string.lower(tostring(p))

	for match in string.gmatch(text, "[^,]+") do
		local text3 = string.lower(trim(match)) -- inferred equivalent call
		if text3 ~= "" and text2 == "requesttype." .. text3 then
			return true
		end
	end

	return false
end

local function isRequestTypeHiddenFromBlackbirdUpsell(p)
	return matchesHiddenRequestTypeList(p, text)
end

return {
	isRequestTypeHiddenFromBlackbirdUpsell = isRequestTypeHiddenFromBlackbirdUpsell,
	matchesHiddenRequestTypeList = matchesHiddenRequestTypeList,
}