local Emoji = require(script.Parent.Sources.Emoji)
local Commands = require(script.Parent.Sources.Commands)
local PresetsExpressions = require(script.Parent.Sources.PresetsExpressions)

return {
	emoji = Emoji,
	commands = Commands,
	presetChat = PresetsExpressions,
}