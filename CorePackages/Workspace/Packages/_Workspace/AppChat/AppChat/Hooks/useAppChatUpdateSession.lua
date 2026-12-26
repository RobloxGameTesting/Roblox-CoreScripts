local SessionService = game:GetService("SessionService")

local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local useEffect = React.useEffect
local useRef = React.useRef

local ChatSessionRefCount = require(script.Parent.ChatSessionRefCount)

return function(flag: boolean?, p)
	local v = flag == nil or flag
	local v2 = p or SessionService
	local ref = useRef(false)

	if v then
		if not ref.current then
			ChatSessionRefCount.acquire(v2)
			ref.current = true
		end
	elseif ref.current then
		ChatSessionRefCount.release(v2)
		ref.current = false
	end

	useEffect(function()
		return function()
			if ref.current then
				ChatSessionRefCount.release(v2)
				ref.current = false
			end
		end
	end, {})
end