-- 3 of 3 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local exports = {}
local srcWorkspace = script.Parent.Parent.Parent
local rootWorkspace = srcWorkspace.Parent

local reactModule = require(rootWorkspace.React)
local useEffect = reactModule.useEffect
local useState = reactModule.useState

local cache = require(srcWorkspace.cache)

local NIL = { __value = "nil placeholder" }

function exports.useReactiveVar(rv)
	local value = rv()

	local _, setValue = useState(value)

	useEffect(function()
		local probablySameValue = rv()
		if value ~= probablySameValue then
			setValue(probablySameValue)
		else
			return rv:onNextChange(setValue)
		end
	end, { value or NIL })

	return value
end

return exports