local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent

local AppCommonLib = require(parent.AppCommonLib)

local function createSduiFocusActivationStore()
	local object = setmetatable({}, { __mode = "v" })

	local function register(key: string, callback)
		local v = object[key]
		if v == nil then
			v = AppCommonLib.Signal.new()
			object[key] = v
		end
		local connection = v:connect(callback)
		return function()
			connection.disconnect()
		end
	end

	local function activate(key: string)
		local entry = object[key]
		if entry then
			entry:fire()
		end
	end

	return {
		register = register,
		activate = activate,
	}
end

return createSduiFocusActivationStore