local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)
local createDictationModeSettingStore = require(script.createDictationModeSettingStore)

return Signals.createComputed(function()
	return createDictationModeSettingStore()
end)