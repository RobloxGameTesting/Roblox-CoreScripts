local PlainTextTypes = require(script.Parent.PlainTextTypes)

local function shouldOfferTranslation(p, flag: boolean): boolean
	if not flag then
		return false
	end
	local translatedText = p.translatedText
	if translatedText == nil then
		return false
	end
	return translatedText.text ~= "" and translatedText.text ~= p.displayText.text
end

local function resolveDisplayText(p, flag: boolean)
	local translatedText = p.translatedText
	if flag and translatedText ~= nil and translatedText.text ~= "" then
		return translatedText.text
	end
	return p.displayText.text
end

return {
	shouldOfferTranslation = shouldOfferTranslation,
	resolveDisplayText = resolveDisplayText,
}