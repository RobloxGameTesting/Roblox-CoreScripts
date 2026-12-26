local ContentProvider = game:GetService("ContentProvider")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local InterstitialAdPlayer = script:FindFirstAncestor("InterstitialAdPlayer")

local Environment = require(InterstitialAdPlayer.Environment)
local StudioPlaceholderVideo = require(InterstitialAdPlayer.Components.StudioPlaceholderVideo)
local types = require(InterstitialAdPlayer.types)

local StudioEnvironment = {}

function StudioEnvironment.new(p: number)
	local heartbeat = RunService.Heartbeat

	local bindableEvent = Instance.new("BindableEvent")

	return {
		heartbeat = heartbeat,
		inputBegan = UserInputService.InputBegan,
		isTypingText = function(): boolean
			return UserInputService:GetFocusedTextBox() ~= nil
		end,
		leaveRequested = bindableEvent.Event,
		openBrowser = function(_: string, _): boolean
			return false
		end,
		closeBrowser = function() end,
		openExternally = function(_: string) end,
		learnMoreUrl = "",
		preloadFonts = function(contentIds)
			ContentProvider:PreloadAsync(contentIds)
		end,

		reportAd = function(_, _: number, _: string, _: string): boolean
			return true
		end,

		reportAdAnalytics = function() end,
		illegalContentReportingUrl = function(_: string, _: number)
			return nil
		end,
		nowMs = function()
			return DateTime.now().UnixTimestampMillis
		end,
		sink = function(_, _, _) end,
		VideoDisplay = StudioPlaceholderVideo.create(heartbeat, p),
	}
end

return StudioEnvironment