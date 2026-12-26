local InterventionShared = script:FindFirstAncestor("InterventionShared")
local parent = InterventionShared.Parent

local React = require(parent.React)
local useEffect = React.useEffect
local useCallback = React.useCallback
local useRef = React.useRef

local GetFFlagEnableUnifiedWebViews = require(parent.SharedFlags).GetFFlagEnableUnifiedWebViews

local BrowserService = game:GetService("BrowserService")
local HttpService = game:GetService("HttpService")
local WebViewService = game:GetService("WebViewService")

local function useWebView(url: string, title: string)
	local ref = useRef(nil)

	local callback = useCallback(function()
		if ref.current then
			ref.current:Disconnect()
			ref.current = nil
		end
	end, { ref })

	local callback2 = useCallback(function()
		if GetFFlagEnableUnifiedWebViews() then
			callback()

			ref.current = WebViewService.OnWindowClosed:Connect(function()
				WebViewService:CloseWindow()
				callback()
			end)

			WebViewService:OpenWindow(url, title, true)
		else
			BrowserService:SendCommand(HttpService:JSONEncode({
				command = "open",
				url = url,
				title = title,
				visible = true,
				isGenericWebview = true,
				enableOverlayReplacement = true,
			}))
		end
	end, { url, title, callback })

	useEffect(function()
		return function()
			callback()
		end
	end, { callback })

	return callback2
end

return useWebView