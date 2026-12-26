local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local React = require(parent.React)

local VoiceEditorView = require(script.Parent.VoiceEditorView)
local useVoiceEditorViewModel = require(script.Parent.useVoiceEditorViewModel)

local function VoiceEditor(p)
	local voiceEditorViewModel = useVoiceEditorViewModel(p)
	return React.createElement(VoiceEditorView, voiceEditorViewModel)
end

return VoiceEditor