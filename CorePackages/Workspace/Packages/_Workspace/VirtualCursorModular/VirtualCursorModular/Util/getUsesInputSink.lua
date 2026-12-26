local Workspace = game:GetService("Workspace")

local VirtualCursorModular = script:FindFirstAncestor("VirtualCursorModular")
local parent = VirtualCursorModular.Parent
local SharedFlags = require(parent.SharedFlags)
local FFlagVirtualCursorInputSink = SharedFlags.FFlagVirtualCursorInputSink

local isInputSinkRolloutEnabled = require(script.Parent.isInputSinkRolloutEnabled)

local function getUsesInputSink(instance, flag: boolean)
	assert(FFlagVirtualCursorInputSink, "getUsesInputSink should only be called when VirtualCursorInputSink is enabled")

	if flag then
		local layerCollector = instance:FindFirstAncestorWhichIsA("LayerCollector")
		return layerCollector ~= nil
			and layerCollector.Enabled
			and isInputSinkRolloutEnabled(layerCollector.InputSinkEnabled)
	end
	return isInputSinkRolloutEnabled(Workspace.InputSinkEnabled)
end

return getUsesInputSink