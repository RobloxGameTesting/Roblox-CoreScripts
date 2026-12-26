local GenericChallenges = script:FindFirstAncestor("GenericChallenges")
local ChallengeHeaders = require(script.Parent.ChallengeHeaders)
local BuildChallengeWebViewUrl = require(script.Parent.BuildChallengeWebViewUrl)
local BuildHybridCallback = require(script.Parent.BuildHybridCallback)
local ChallengeParameters = require(GenericChallenges.Types.ChallengeParameters)
local GenericType = require(GenericChallenges.Types.GenericType)
local GetFFlagEnableUnifiedWebViews = require(GenericChallenges.Parent.SharedFlags).GetFFlagEnableUnifiedWebViews
local FFlagHideChallengeWebViewsUntilDisplayed = require(script.Parent.Flags.FFlagHideChallengeWebViewsUntilDisplayed)
local FFlagReleaseTextBoxFocusOnChallengeOpen = require(script.Parent.Flags.FFlagReleaseTextBoxFocusOnChallengeOpen)

local BrowserService = game:GetService("BrowserService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local WebViewService = if GetFFlagEnableUnifiedWebViews() then game:GetService("WebViewService") else nil
local webViewHasHideHeader = game:GetEngineFeature("WebViewHasHideHeader")

local defineFastInt = game:DefineFastInt("HiddenChallengeWebViewTimeoutSeconds", 3)

local ChallengeWebView = {}
ChallengeWebView.__index = ChallengeWebView

function ChallengeWebView.new(data)
	local self = {}

	if GetFFlagEnableUnifiedWebViews() then
		self.webViewService = data.webViewService or WebViewService
	else
		self.browserService = data.browserService or BrowserService
	end

	local challengeHeaders
	if data.rawResponseHeaders ~= nil then
		challengeHeaders = ChallengeHeaders.new(data.rawResponseHeaders)
	end
	local typed = if challengeHeaders ~= nil then challengeHeaders.challengeType.typed else nil
	self.opensVisible = not (FFlagHideChallengeWebViewsUntilDisplayed and (typed == GenericType.Captcha or typed == GenericType.CaptchaV2 or typed == GenericType.ProofOfWork or typed == GenericType.Turnstile))

	self.visible = self.opensVisible
	self.isOpen = false
	self.openGeneration = 0

	self.challengeUrl = BuildChallengeWebViewUrl(challengeHeaders, data.challengeType, data.challengeParameters)

	self.title = data.title
	if data.hybridCallback ~= nil then
		self.hybridCallback = data.hybridCallback
	end
	if data.closeCallback ~= nil then
		self.closeCallback = data.closeCallback
	end
	if data.openCallback ~= nil then
		self.openCallback = data.openCallback
	end

	self.hybridCallbackConnection = nil

	self.modal = false

	if data.modal ~= nil then
		self.modal = data.modal
	end
	return setmetatable(self, ChallengeWebView)
end

function ChallengeWebView:setCloseCallback(closeCallback)
	if GetFFlagEnableUnifiedWebViews() then
		function self.closeCallback()
			self.webViewService:CloseWindow()
			closeCallback()
		end
	else
		self.closeCallback = closeCallback
	end
end

function ChallengeWebView:setOpenCallback(openCallback)
	self.openCallback = openCallback
end

function ChallengeWebView:setHybridCallback(hybridCallback)
	self.hybridCallback = hybridCallback
end

local function openUnifiedWebView(webViewService, challengeUrl: string, title: string, isVisible: boolean)
	if FFlagHideChallengeWebViewsUntilDisplayed and webViewHasHideHeader and not isVisible then
		webViewService:OpenWindowV2(challengeUrl, {
			Title = title,
			IsVisible = isVisible,
		})
	else
		webViewService:OpenWindow(challengeUrl, title, isVisible)
	end
end

local function releaseFocusedTextBox() -- 2 equivalent calls inferred from this helper
	local focusedTextBox = UserInputService:GetFocusedTextBox()
	if focusedTextBox then
		focusedTextBox:ReleaseFocus()
	end
end

local function mutateUnifiedWebViewVisibility(webViewService, challengeUrl: string, title: string, visible: boolean) -- 1 equivalent call inferred from this helper
	webViewService:MutateWindow(challengeUrl, title, visible, "")
end

function ChallengeWebView:setVisible(visible: boolean)
	if self.visible == visible or not self.isOpen then
		return
	end

	self.visible = visible

	if FFlagReleaseTextBoxFocusOnChallengeOpen and visible then
		releaseFocusedTextBox() -- inferred equivalent call
	end

	if GetFFlagEnableUnifiedWebViews() then
		mutateUnifiedWebViewVisibility(self.webViewService, self.challengeUrl, self.title, visible) -- inferred equivalent call
	else
		self.browserService:SendCommand(HttpService:JSONEncode({
			command = "config",
			visible = visible,
		}))
	end
end

function ChallengeWebView:open()
	assert(self.hybridCallback ~= nil, "hybrid callback has not been initialized")
	if self.openCallback ~= nil then
		self.openCallback()
	end

	if GetFFlagEnableUnifiedWebViews() then
		self.hybridCallbackConnection = self.webViewService.OnJavaScriptCall:Connect(self.hybridCallback)
	else
		self.hybridCallbackConnection = self.browserService.JavaScriptCallback:Connect(self.hybridCallback)
	end
	local closeCallback = self.closeCallback
	if not self.opensVisible then
		closeCallback = function()
			self.isOpen = false
			self.visible = self.opensVisible
			if self.closeCallback ~= nil then
				self.closeCallback()
			end
		end
	end
	if closeCallback ~= nil then
		if GetFFlagEnableUnifiedWebViews() then
			self.closeCallbackConnection = self.webViewService.OnWindowClosed:Connect(closeCallback)
		else
			self.closeCallbackConnection = self.browserService.BrowserWindowClosed:Connect(closeCallback)
		end
	end
	assert(string.len(self.challengeUrl) > 0, "challenge url must have been constructed")
	assert(self.hybridCallbackConnection ~= nil, "hybrid callback connection should be initialized")

	if FFlagReleaseTextBoxFocusOnChallengeOpen and self.visible then
		releaseFocusedTextBox() -- inferred equivalent call
	end

	self.isOpen = true
	self.openGeneration += 1
	if GetFFlagEnableUnifiedWebViews() then
		openUnifiedWebView(self.webViewService, self.challengeUrl, self.title, self.visible)
	else
		local json = HttpService:JSONEncode({
			command = "open",
			url = self.challengeUrl,
			title = self.title,
			visible = self.visible,
			modal = self.modal,
			isGenericWebview = true,
			enableOverlayReplacement = true,
		})
		self.browserService:SendCommand(json)
	end

	if not self.visible then
		local duration = defineFastInt
		if duration <= 0 then
			duration = 3
		end
		local openGeneration = self.openGeneration
		task.delay(duration, function()
			if self.isOpen and self.openGeneration == openGeneration and not self.visible then
				self:setVisible(true)
			end
		end)
	end
end

function ChallengeWebView:close()
	self.isOpen = false
	self.visible = self.opensVisible
	if self.hybridCallbackConnection ~= nil then
		self.hybridCallbackConnection:Disconnect()
	end

	if GetFFlagEnableUnifiedWebViews() then
		self.webViewService:CloseWindow()
	else
		self.browserService:CloseBrowserWindow()
	end

	if self.closeCallbackConnection ~= nil then
		self.closeCallbackConnection:Disconnect()
	end
end

return ChallengeWebView