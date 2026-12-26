local HttpService = game:GetService("HttpService")

local parent = script.Parent
local parent2 = parent.Parent

local GetFFlagEnableUnifiedWebViews = require(parent2.SharedFlags).GetFFlagEnableUnifiedWebViews

local function createWebViewWindow(data)
	local isOpen = false
	local onClosed
	local windowClosedConnection

	local function handleClosed() -- 3 equivalent calls inferred from this helper
		if not isOpen then
			return
		end
		isOpen = false
		local onClosed2 = onClosed
		onClosed = nil
		if onClosed2 then
			onClosed2()
		end
	end

	local function ensureConnected()
		if windowClosedConnection then
			return
		end
		if data.isUnifiedWebViewEnabled() then
			windowClosedConnection = data.webViewService.OnWindowClosed:Connect(function()
				if isOpen then
					data.webViewService:CloseWindow()
				end
				handleClosed() -- inferred equivalent call
			end)
		else
			windowClosedConnection = data.browserService.BrowserWindowClosed:Connect(handleClosed)
		end
	end

	local function open(url: string, title: string, p)
		ensureConnected()
		handleClosed() -- inferred equivalent call

		isOpen = true
		onClosed = p and p.onClosed

		local windowType = p and p.windowType
		if data.isUnifiedWebViewEnabled() then
			if windowType == "Dialog" then
				data.webViewService:OpenWindow(url, title, true, nil, windowType)
			else
				data.webViewService:OpenWindow(url, title, true)
			end
		else
			data.browserService:SendCommand(HttpService:JSONEncode({
				command = "open",
				url = url,
				title = title,
				visible = true,
				isGenericWebview = true,
				enableOverlayReplacement = true,
			}))
		end
	end

	local function close()
		if not isOpen then
			return
		end
		if data.isUnifiedWebViewEnabled() then
			data.webViewService:CloseWindow()
		else
			data.browserService:CloseBrowserWindow()
		end
		handleClosed() -- inferred equivalent call
	end

	return {
		open = open,
		close = close,
		isOpen = function()
			return isOpen
		end,
	}
end

local webViewWindow

local function getDefault()
	if not webViewWindow then
		webViewWindow = createWebViewWindow({
			webViewService = game:GetService("WebViewService"),
			browserService = game:GetService("BrowserService"),
			isUnifiedWebViewEnabled = GetFFlagEnableUnifiedWebViews,
		})
	end
	return webViewWindow
end

return {
	createWebViewWindow = createWebViewWindow,
	getDefault = getDefault,
}