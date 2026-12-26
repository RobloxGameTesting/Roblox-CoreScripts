local text = game:DefineFastString(
	"BuildAgentRollbackVersionPrompt",
	"<system_reminder>The user reverted the game to version {versionNumber}. Call restore_version."
)

local text2 = game:DefineFastString(
	"BuildAgentRollbackNotePrompt",
	" Add note title {title} and description {description}"
)

local function fill(text: string, dict): string -- 2 equivalent calls inferred from this helper
	return (text:gsub("{(%w+)}", function(key)
		return tostring(dict[key])
	end))
end

local function buildAgentRollbackPrompt(versionNumber: number, title: string?, description: string?)
	local result = fill(text, { versionNumber = versionNumber }) -- inferred equivalent call
	local result2 = ""
	if title ~= nil and title ~= "" and description ~= nil and description ~= "" then
		result2 = fill(text2, { -- inferred equivalent call
			title = title,
			description = description,
		})
	end
	return result .. result2 .. "</system_reminder>"
end

return buildAgentRollbackPrompt