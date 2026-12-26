local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local useContext = React.useContext

local PluginContext = require(script.Parent.PluginContext)
local isPluginElevated = require(script.Parent.isPluginElevated)

local function usePlugin()
	local Plugin = useContext(PluginContext)
	if Plugin and Plugin ~= React.None then
		return Plugin, isPluginElevated(Plugin)
	end
	return nil, false
end

return usePlugin