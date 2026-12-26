local WebViewUtils = script:FindFirstAncestor("WebViewUtils")
local parent = WebViewUtils.Parent

local React = require(parent.React)
local useEffect = React.useEffect
local useCallback = React.useCallback
local useRef = React.useRef

local SharedFlags = require(parent.SharedFlags)
local GetFFlagEnableUnifiedWebViews = SharedFlags.GetFFlagEnableUnifiedWebViews
local FFlagAppNavMyStatsTab = SharedFlags.FFlagAppNavMyStatsTab

local FFlagUseWebViewSessionInOpenWebView = require(script.Parent.Flags.FFlagUseWebViewSessionInOpenWebView)
local openWebViewSession = require(script.Parent.openWebViewSession)

local BrowserService = game:GetService("BrowserService")
local HttpService = game:GetService("HttpService")
local WebViewService = game:GetService("WebViewService")

local function useOpenWebView()
	local ref = useRef(nil)
	local ref2 = useRef(nil)

	local callback = useCallback(function()
		if ref.current then
			ref.current:Disconnect()
			ref.current = nil
		end
		if ref2.current then
			ref2.current()
			ref2.current = nil
		end
	end, { ref, ref2 })

	local callback2 = useCallback(function(url: string, title: string, callback2)
		if FFlagUseWebViewSessionInOpenWebView then
			callback()

			local _, current = openWebViewSession(url, title, if FFlagAppNavMyStatsTab then callback2 else nil)
			ref2.current = current
		elseif GetFFlagEnableUnifiedWebViews() then
			callback()

			ref.current = WebViewService.OnWindowClosed:Connect(function()
				WebViewService:CloseWindow()
				callback()
				if FFlagAppNavMyStatsTab and callback2 then
					callback2()
				end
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
	end, { callback })

	useEffect(function()
		return function()
			callback()
		end
	end, { callback })

	return callback2
end

return useOpenWebView