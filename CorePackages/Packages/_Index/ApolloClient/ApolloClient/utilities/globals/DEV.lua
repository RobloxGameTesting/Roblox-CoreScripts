local DEV = {}
local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent
local LuauPolyfill = require(parent2.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean
local default = require(script.Parent.Parent.common.global).default

local function getDEV() -- 1 equivalent call inferred from this helper
	local _, result = xpcall(function()
		return Boolean.toJSBoolean(_G.__DEV__)
	end, function()
		default.__DEV__ = true

		return default.__DEV__
	end)
	return result
end

DEV.default = getDEV() -- inferred equivalent call
return DEV