local BuildExperience = script:FindFirstAncestor("BuildExperience")

local FIntBuildChatPasteAttachmentMinCharacters = require(BuildExperience.Flags.FIntBuildChatPasteAttachmentMinCharacters)

local FIntBuildChatPasteAttachmentMaxUtf16CodeUnits = require(BuildExperience.Flags.FIntBuildChatPasteAttachmentMaxUtf16CodeUnits)
local getUtf16Length = require(BuildExperience.utils.getUtf16Length)

local function getPasteOutcome(value: string): string
	if assert(utf8.len(value), "Pasted text must be valid UTF-8") < FIntBuildChatPasteAttachmentMinCharacters then
		return "UnderThreshold"
	elseif getUtf16Length(value) > FIntBuildChatPasteAttachmentMaxUtf16CodeUnits then
		return "OverThreshold"
	end
	return "WithinThreshold"
end

return getPasteOutcome