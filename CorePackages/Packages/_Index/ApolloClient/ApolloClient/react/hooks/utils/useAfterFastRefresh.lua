-- 3 of 3 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there

local exports = {}
local srcWorkspace = script.Parent.Parent.Parent.Parent
local rootWorkspace = srcWorkspace.Parent

local reactModule = require(rootWorkspace.React)
local useEffect = reactModule.useEffect
local useRef = reactModule.useRef

function exports.useAfterFastRefresh(effectFn)
	if _G.__DEV__ then
		local didRefresh = useRef(false)
		useEffect(function()
			return function()
				didRefresh.current = true
			end
		end, {})
		useEffect(function()
			if didRefresh.current == true then
				didRefresh.current = false
				effectFn()
			end
		end, {})
	end
end

return exports