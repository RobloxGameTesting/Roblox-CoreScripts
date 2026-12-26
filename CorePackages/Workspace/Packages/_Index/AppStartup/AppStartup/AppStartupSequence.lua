local ScriptContext = game:GetService("ScriptContext")
local luaAppCompression = game:GetEngineFeature("LuaAppCompression")
local AppStartup = script:FindFirstAncestor("AppStartup")
local parent = AppStartup.Parent
local AppCommonLib = require(parent.AppCommonLib)
local Signal = AppCommonLib.Signal

local AppStartupSequence = ({})

AppStartupSequence.__index = AppStartupSequence

function AppStartupSequence.new()
	local self = {
		changed = Signal.new(),
		isInteractive = false,
	}
	setmetatable(self, AppStartupSequence)
	return self
end

function AppStartupSequence:setInteractive()
	if self.isInteractive then
		return
	end
	self.isInteractive = true

	if luaAppCompression then
		ScriptContext:CompressLuaApp()
	end

	self.changed:fire()
end

AppStartupSequence.default = AppStartupSequence.new()

return AppStartupSequence