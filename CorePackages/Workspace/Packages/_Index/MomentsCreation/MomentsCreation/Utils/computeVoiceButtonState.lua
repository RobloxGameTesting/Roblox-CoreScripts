local function trimWhitespace(text: string): string -- 1 equivalent call inferred from this helper
	return (text:gsub("^%s*(.-)%s*$", "%1"))
end

local function computeVoiceButtonState(data)
	local isLoading = data.ttsState == "loading"
	local isError = data.ttsState == "error"

	local trimmedWhitespace = trimWhitespace(data.text) -- inferred equivalent call
	local v = utf8.len(trimmedWhitespace) or 0
	local flag = trimmedWhitespace ~= data.lastGeneratedText

	local isModerated = isError and data.errorReason == "moderated" and not flag

	local isTooManyDigits = isError and data.errorReason == "tooManyDigits" and not flag
	local charCount = utf8.len(data.text) or 0
	local isOverLimit = charCount > data.maxChars

	local hasGenerated = data.hasGenerated or data.lastSavedText ~= ""

	local flag2 = trimmedWhitespace:match("%w") ~= nil
	local v2 = v > 0 and not isOverLimit and flag2

	local v3 = isError and not isModerated and not isTooManyDigits
	local canGenerate = (v == 0 and hasGenerated and flag or v2) and (flag or v3) and not isLoading

	local hasGenerated2 = data.hasGenerated or data.hasCleared
	local flag3 = data.lastGeneratedText ~= data.lastSavedText
	local v4 = data.hasGenerated and (data.startTime or 0) ~= (data.lastSavedStartTime or 0)
	local v5 = data.hasGenerated and (data.voiceId or 0) ~= (data.lastSavedVoiceId or 0)

	local showSave = hasGenerated2 and (flag3 or v4 or v5) and not flag and not isLoading and not isError

	return {
		isGenerating = isLoading,
		isError = isError,
		charCount = charCount,
		isOverLimit = isOverLimit,
		canGenerate = canGenerate,
		isModerated = isModerated,
		isTooManyDigits = isTooManyDigits,
		showSave = showSave,
	}
end

return computeVoiceButtonState