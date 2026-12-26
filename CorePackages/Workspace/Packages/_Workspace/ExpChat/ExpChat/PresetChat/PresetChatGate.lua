local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local React = require(parent.React)

local Constants = require(script.Parent.Constants)
local useLayoutMode = require(script.Parent.useLayoutMode)
local usePresetSurfaceAvailable = require(script.Parent.usePresetSurfaceAvailable)

local function PresetChatGate(props)
	local presetSurfaceAvailable = usePresetSurfaceAvailable(props.targetTextChannel)
	local layoutMode = useLayoutMode()
	if not presetSurfaceAvailable then
		return nil
	end
	if props.layoutMode ~= nil and layoutMode ~= props.layoutMode then
		return nil
	end
	return React.createElement(React.Fragment, nil, props.children)
end

return React.memo(PresetChatGate)