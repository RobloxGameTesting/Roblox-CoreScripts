local WebViewUtils = script:FindFirstAncestor("WebViewUtils")
local parent = WebViewUtils.Parent

local GetFFlagEnableUnifiedWebViews = require(parent.SharedFlags).GetFFlagEnableUnifiedWebViews

local BrowserService = game:GetService("BrowserService")
local HttpService = game:GetService("HttpService")
local WebViewService = game:GetService("WebViewService")

local function openUnified(url: string, title: string, callback)
	local onWindowClosedConnection
	local done = false

	local function stopListening() -- 1 equivalent call inferred from this helper
		if onWindowClosedConnection ~= nil then
			onWindowClosedConnection:Disconnect()
			onWindowClosedConnection = nil
		end
	end

	local function close() -- 1 equivalent call inferred from this helper
		if done then
			return
		end
		done = true
		stopListening() -- inferred equivalent call
		WebViewService:CloseWindow()
	end

	onWindowClosedConnection = WebViewService.OnWindowClosed:Connect(function()
		close() -- inferred equivalent call
		if callback then
			callback()
		end
	end)

	WebViewService:OpenWindow(url, title, true)

	return close, stopListening
end

local function openBrowser(url: string, title: string, callback)
	local browserWindowClosedConnection
	local done = false

	local function stopListening() -- 2 equivalent calls inferred from this helper
		if browserWindowClosedConnection ~= nil then
			browserWindowClosedConnection:Disconnect()
			browserWindowClosedConnection = nil
		end
	end

	if callback then
		browserWindowClosedConnection = BrowserService.BrowserWindowClosed:Connect(function()
			done = true
			stopListening() -- inferred equivalent call
			callback()
		end)
	end

	BrowserService:SendCommand(HttpService:JSONEncode({
		command = "open",
		url = url,
		title = title,
		visible = true,
		isGenericWebview = true,
		enableOverlayReplacement = true,
	}))

	local function close()
		if done then
			return
		end
		done = true
		stopListening() -- inferred equivalent call
		BrowserService:CloseBrowserWindow()
	end

	return close, stopListening
end

local function openWebViewSession(url: string, title: string, callback)
	if GetFFlagEnableUnifiedWebViews() then
		return openUnified(url, title, callback)
	end

	return openBrowser(url, title, callback)
end

return openWebViewSession