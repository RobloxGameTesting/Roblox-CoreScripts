local GlobalHelpCommand = require(script.GlobalHelpCommand)
local GlobalClearCommand = require(script.GlobalClearCommand)
local GlobalMuteCommand = require(script.GlobalMuteCommand)
local GlobalUnmuteCommand = require(script.GlobalUnmuteCommand)
local GlobalOnlineCommand = require(script.GlobalOnlineCommand)

local expChatGlobalUserCountEnabled = game:GetEngineFeature("ExpChatGlobalUserCountEnabled")
local defineFastFlag = game:DefineFastFlag("ExpChatEnableGlobalOnlineCommand", false)

local types = require(script.types)

local function getGlobalEnabledCommands()
	local commands = {}

	table.insert(commands, GlobalClearCommand)
	table.insert(commands, GlobalHelpCommand)
	table.insert(commands, GlobalMuteCommand)
	table.insert(commands, GlobalUnmuteCommand)

	if expChatGlobalUserCountEnabled and defineFastFlag then
		table.insert(commands, GlobalOnlineCommand)
	end

	return commands
end

return {
	getGlobalEnabledCommands = getGlobalEnabledCommands,
	GlobalHelpCommand = GlobalHelpCommand,
	GlobalClearCommand = GlobalClearCommand,
	GlobalMuteCommand = GlobalMuteCommand,
	GlobalUnmuteCommand = GlobalUnmuteCommand,
	GlobalOnlineCommand = GlobalOnlineCommand,
}