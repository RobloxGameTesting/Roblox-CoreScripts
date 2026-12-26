-- 1 of 1 functions is the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and takes its names from there

local Maybe = {}

function Maybe.maybe(thunk)
	local _, result, hasReturned = xpcall(function()
		return thunk(), true
	end, function() end)
	if hasReturned then
		return result
	end

	return nil
end

return Maybe