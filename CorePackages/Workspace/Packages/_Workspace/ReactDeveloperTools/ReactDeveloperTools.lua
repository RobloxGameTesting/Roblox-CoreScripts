local parent = script.Parent

local defineFastFlag = game:DefineFastFlag("DebugLuaAppEnableReactDevTools", false)

local profileOnStart = game:DefineFastFlag("DebugLuaAppsReactDevToolsProfileOnStart", false)
local host = game:DefineFastString("DebugLuaAppReactDevToolsHost", "localhost")
local port = game:DefineFastInt("DebugLuaAppReactDevToolsPort", 8097)

local function startup(flag: boolean?)
	if defineFastFlag or flag then
		_G.__PROFILE__ = true
		_G.__DEV__ = true

		local ReactDevtoolsCore = require(parent.Dev.ReactDevtoolsCore)
		ReactDevtoolsCore.backend.connectToDevtools({
			host = host,
			port = port,
			profileOnStart = profileOnStart,
		})
	end
end

return { startup = startup }