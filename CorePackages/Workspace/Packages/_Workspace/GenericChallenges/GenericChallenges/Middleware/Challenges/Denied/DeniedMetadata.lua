local GenericChallenges = script:FindFirstAncestor("GenericChallenges")

local ChallengeMetadata = require(GenericChallenges.Types.ChallengeMetadata)

local function getPrompt(player)
	local promptUser = player.promptUser
	local prompt = if typeof(promptUser) == "table" then promptUser.prompt else nil
	return if typeof(prompt) == "string" then prompt else nil
end

return {
	getPrompt = getPrompt,
	DeniedReason = { PromptUser = "DENIED_REASON_PROMPT_USER" },

	DeniedPrompt = {
		WasmGameJoinRedirect = "DENIED_PROMPT_WASM_GAME_JOIN_REDIRECT",
		WasmInExpDeny = "DENIED_PROMPT_WASM_IN_EXP_DENY",
	},
}