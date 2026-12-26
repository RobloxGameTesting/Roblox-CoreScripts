local InlineRichText = script:FindFirstAncestor("InlineRichText")
local parent = InlineRichText.Parent

local WebViewService = game:GetService("WebViewService")
local BrowserService = game:GetService("BrowserService")
local HttpService = game:GetService("HttpService")

local GetFFlagEnableUnifiedWebViews = require(parent.SharedFlags).GetFFlagEnableUnifiedWebViews

local function openWebView(url: string)
	if GetFFlagEnableUnifiedWebViews() then
		local onWindowClosedConnection

		onWindowClosedConnection = WebViewService.OnWindowClosed:Connect(function()
			WebViewService:CloseWindow()
			if onWindowClosedConnection then
				onWindowClosedConnection:Disconnect()
				onWindowClosedConnection = nil
			end
		end)
		WebViewService:OpenWindow(url, "", true)
		return
	end
	BrowserService:SendCommand(HttpService:JSONEncode({
		command = "open",
		url = url,
		title = "",
		visible = true,
		isGenericWebview = true,
		enableOverlayReplacement = true,
	}))
end

return openWebView