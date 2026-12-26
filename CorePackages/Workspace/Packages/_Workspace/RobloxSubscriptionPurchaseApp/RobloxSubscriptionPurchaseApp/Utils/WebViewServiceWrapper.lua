local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent

local GetFFlagEnableUnifiedWebViews = require(parent.SharedFlags).GetFFlagEnableUnifiedWebViews

local BrowserService = game:GetService("BrowserService")
local HttpService = game:GetService("HttpService")
local WebViewService = game:GetService("WebViewService")

local WebViewServiceWrapper = {}
WebViewServiceWrapper.__index = WebViewServiceWrapper

function WebViewServiceWrapper.new(options)
	local v = {}

	if GetFFlagEnableUnifiedWebViews() then
		v.webViewService = options.webViewService or WebViewService
	end

	v.title = options.title
	v.url = options.url
	v.closeCallbackConnection = nil

	local self = setmetatable(v, WebViewServiceWrapper)

	self:setCloseCallback(options.closeCallback or function() end)

	return self
end

function WebViewServiceWrapper:setCloseCallback(closeCallback)
	if GetFFlagEnableUnifiedWebViews() then
		function self.closeCallback()
			self:close()
			if closeCallback ~= nil then
				closeCallback()
			end
		end
	else
		self.closeCallback = closeCallback
	end
end

function WebViewServiceWrapper:setOpenCallback(openCallback)
	self.openCallback = openCallback
end

function WebViewServiceWrapper:open()
	if self.openCallback ~= nil then
		self.openCallback()
	end

	if self.closeCallback ~= nil and GetFFlagEnableUnifiedWebViews() then
		self.closeCallbackConnection = self.webViewService.OnWindowClosed:Connect(self.closeCallback)
	end
	if self.closeCallback ~= nil and not GetFFlagEnableUnifiedWebViews() then
		self.closeCallbackConnection = BrowserService.BrowserWindowClosed:Connect(self.closeCallback)
	end

	if GetFFlagEnableUnifiedWebViews() then
		self.webViewService:OpenWindow(self.url, self.title, true)
	else
		local json = HttpService:JSONEncode({
			command = "open",
			url = self.url,
			title = self.title,
			visible = true,
			isGenericWebview = true,
			enableOverlayReplacement = true,
		})
		BrowserService:SendCommand(json)
	end
end

function WebViewServiceWrapper:close()
	if GetFFlagEnableUnifiedWebViews() then
		self.webViewService:CloseWindow()
	end

	if self.closeCallbackConnection ~= nil then
		self.closeCallbackConnection:Disconnect()
	end
end

return WebViewServiceWrapper