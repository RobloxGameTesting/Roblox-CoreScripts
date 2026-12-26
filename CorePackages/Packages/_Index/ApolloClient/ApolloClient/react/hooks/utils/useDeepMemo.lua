-- 1 of 2 functions is the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and takes its names from there; others: the main chunk

local UseDeepMemo = {}

local parent = script.Parent.Parent.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local useRef = React.useRef
local equal = require(parent.jsutils.equal)

function UseDeepMemo.useDeepMemo(memoFn, key)
	local ref = useRef(nil)
	if not ref.current or not equal(key, ref.current.key) then
		ref.current = { key = key, value = memoFn() }
	end

	return ref.current.value
end

return UseDeepMemo