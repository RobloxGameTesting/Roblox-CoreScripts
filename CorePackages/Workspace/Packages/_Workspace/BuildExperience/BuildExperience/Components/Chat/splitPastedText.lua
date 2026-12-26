local BuildExperience = script:FindFirstAncestor("BuildExperience")

local FIntBuildChatPasteAttachmentMinCharacters = require(BuildExperience.Flags.FIntBuildChatPasteAttachmentMinCharacters)

local FIntBuildChatPasteAttachmentMaxUtf16CodeUnits = require(BuildExperience.Flags.FIntBuildChatPasteAttachmentMaxUtf16CodeUnits)
local FFlagBuildChatPasteDetectedTelemetry = require(BuildExperience.Flags.FFlagBuildChatPasteDetectedTelemetry)
local FIntBuildChatPasteDetectedMinCharacters = require(BuildExperience.Flags.FIntBuildChatPasteDetectedMinCharacters)
local getPlatform = require(BuildExperience.utils.getPlatform)
local getUtf16Length = require(BuildExperience.utils.getUtf16Length)

local defineFastFlag = game:DefineFastFlag("BuildChatPasteCursorUtf16Android", false)
local defineFastFlag2 = game:DefineFastFlag("BuildChatPasteCursorUtf16IOS", false)

local minMinCharacters = if FFlagBuildChatPasteDetectedTelemetry
	then math.min(FIntBuildChatPasteDetectedMinCharacters, FIntBuildChatPasteAttachmentMinCharacters)
	else nil

local function getByteOffsetFromUtf16(text: string, p: number)
	local sum = 1
	for k, v in utf8.codes(text) do
		if sum == p then
			return k
		end
		sum += v > 65535 and 2 or 1
	end
	return if sum == p then #text + 1 else nil
end

local function countsCursorInUtf16() -- 1 equivalent call inferred from this helper
	local platform = getPlatform()
	return platform == Enum.Platform.Android and defineFastFlag or platform == Enum.Platform.IOS and defineFastFlag2
end

local function getPasteAt(p: string, text: string, cursorPosition: number)
	local difference = #text - #p

	if
		cursorPosition < 1
		or string.sub(text, 1, cursorPosition - 1) .. string.sub(text, cursorPosition + difference) ~= p
	then
		return nil
	end
	local pastedText = string.sub(text, cursorPosition, cursorPosition + difference - 1)

	local result = utf8.len(pastedText)
	if result ~= nil then
		local v
		if FFlagBuildChatPasteDetectedTelemetry then
			v = result >= minMinCharacters
		else
			v = result >= FIntBuildChatPasteAttachmentMinCharacters
				and getUtf16Length(pastedText) <= FIntBuildChatPasteAttachmentMaxUtf16CodeUnits
		end
		if v then
			return { pastedText = pastedText, cursorPosition = cursorPosition }
		end
	end

	return nil
end

local function splitPastedText(p: string, text: string, p2: number)
	local difference = #text - #p

	if
		(if FFlagBuildChatPasteDetectedTelemetry then difference < minMinCharacters else difference < FIntBuildChatPasteAttachmentMinCharacters)
		or p2 < 1
	then
		return nil
	end

	local cursorPosition = if countsCursorInUtf16() then getByteOffsetFromUtf16(text, p2) else p2 -- inferred equivalent call

	if cursorPosition == nil then
		return nil
	end
	local pasteAt = getPasteAt(p, text, cursorPosition - difference)
	local pasteAt2 = getPasteAt(p, text, cursorPosition)

	if pasteAt ~= nil and pasteAt2 ~= nil then
		return nil
	end
	return pasteAt or pasteAt2
end

return splitPastedText