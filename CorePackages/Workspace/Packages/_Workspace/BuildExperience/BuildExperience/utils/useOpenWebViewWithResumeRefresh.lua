local AppLifecycleObserverService = game:GetService("AppLifecycleObserverService")

local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local useOpenWebView = require(parent.WebViewUtils).useOpenWebView

local function useOpenWebViewWithResumeRefresh(p: string, p2: string, callback, p3)
	local openWebView = useOpenWebView()
	local ref = React.useRef(false)
	local ref2 = React.useRef(false)
	local callback2 = React.useCallback(function()
		if not ref.current then
			return
		end
		ref.current = false
		if callback ~= nil then
			callback()
		end
	end, { callback })
	local callback3 = React.useCallback(function()
		if not ref2.current then
			return
		end
		ref2.current = false
		ref.current = false
		if callback ~= nil then
			callback()
		end
	end, { callback })

	React.useEffect(function()
		if callback == nil then
			return function() end
		end

		local onUnhideConnection = (p3 or AppLifecycleObserverService).OnUnhide:Connect(callback2)
		return function()
			ref.current = false
			ref2.current = false
			onUnhideConnection:Disconnect()
		end
	end, { p3, callback2, callback })

	return React.useCallback(function()
		ref.current = callback ~= nil
		ref2.current = callback ~= nil
		openWebView(p, p2, if callback ~= nil then callback3 else nil)
	end, { callback3, callback, openWebView, p2, p })
end

return useOpenWebViewWithResumeRefresh