local DeepLink = script:FindFirstAncestor("DeepLink")
local parent = DeepLink.Parent

local Signals = require(parent.Signals)
local DeepLinkLuaPostAuthReceiverStatus = require(DeepLink.Enums.DeepLinkLuaPostAuthReceiverStatus)

local function createDeepLinkConnectionStore()
	local signal, setLastDetectedPostAuthUrl = Signals.createSignal(nil)
	local signal2, fn = Signals.createSignal(DeepLinkLuaPostAuthReceiverStatus.Disconnected)

	return {
		setDeepLinkLuaPostAuthReceiverStatus = function(p, deepLinkLuaPostAuthReceiverStatus: string?)
			if p == DeepLinkLuaPostAuthReceiverStatus.Ready then
				if deepLinkLuaPostAuthReceiverStatus then
					setLastDetectedPostAuthUrl(deepLinkLuaPostAuthReceiverStatus)
				end
			else
				setLastDetectedPostAuthUrl(nil)
			end
			fn(p)
		end,
		getDeepLinkLuaPostAuthReceiverStatus = signal2,
		setLastDetectedPostAuthUrl = setLastDetectedPostAuthUrl,
		getLastDetectedPostAuthUrl = signal,
	}
end

return Signals.createComputed(createDeepLinkConnectionStore)