-- 1 of 1 functions is the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and takes its names from there

local CreateSignalIfSupported = {}

function CreateSignalIfSupported.createSignalIfSupported()
	local AbortController = _G.AbortController
	if typeof(AbortController) == "nil" then
		return { controller = false, signal = false }
	end
	local controller = AbortController.new()
	local signal = controller.signal
	return { controller = controller, signal = signal }
end

return CreateSignalIfSupported